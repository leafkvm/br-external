#!/usr/bin/env python3
"""Publish a complete firmware variant pair; never read OSS or change channels."""

import argparse
import os
from pathlib import Path
import re
import sys
from threading import Event, Thread
from time import monotonic

from blake3 import blake3
import oss2
from oss2.credentials import EnvironmentVariableCredentialsProvider

VARIANTS = ("se", "ne")
STORAGE_OPTION = 'BR2_LEAFKVM_ONBOARD_STORAGE_EMULATION'


class UploadProgress:
    def __init__(self, key, total):
        self.key, self.total = key, total
        self.transferred = self.last_bytes = 0
        self.last_time = monotonic()
        self.stopped = Event()
        self.thread = Thread(target=self.run, daemon=True)

    def __call__(self, consumed, _total):
        self.transferred = consumed

    def report(self, status):
        now, transferred = monotonic(), self.transferred
        speed = (transferred - self.last_bytes) / max(now - self.last_time, 1e-9)
        mib = 1024 * 1024
        print(f'{status} {self.key}: {transferred / self.total:.1%} '
              f'({transferred / mib:.1f}/{self.total / mib:.1f} MiB), '
              f'{speed / mib:.2f} MiB/s', flush=True)
        self.last_time, self.last_bytes = now, transferred

    def run(self):
        while not self.stopped.wait(30):
            self.report('Uploading')

    def __enter__(self):
        self.report('Uploading')
        self.thread.start()
        return self

    def __exit__(self, exc_type, _exc, _tb):
        self.stopped.set()
        self.thread.join()
        if exc_type is None:
            self.transferred = self.total
        self.report('Uploaded' if exc_type is None else 'Failed')


def upload(bucket, key, body, size, content_type):
    with UploadProgress(key, size) as progress:
        bucket.put_object(key, body, headers={
            'x-oss-forbid-overwrite': 'true', 'Content-Type': content_type,
        }, progress_callback=progress)


def digest(stream):
    hasher = blake3()
    while chunk := stream.read(1024 * 1024):
        hasher.update(chunk)
    return hasher.hexdigest()


def release_identity(tag, defconfig, variant):
    match = re.fullmatch(r'rel-([0-9]{4})', tag)
    if not match:
        raise ValueError('Only rel-XXXX releases can be published')
    version = int(match[1])  # OSS versions have no leading zeroes.
    label = re.search(
        r'^BR2_TARGET_ROOTFS_EXT2_LABEL="lks-([0-9a-fA-F]{2})([0-9a-fA-F]{2})-([0-9]{4})([a-z]{2})"$',
        defconfig.read_text(), re.MULTILINE,
    )
    if not label or int(label[3]) != version or label[4] != variant:
        raise ValueError('Rootfs label must contain model/major and match the release version and variant')
    return f'{int(label[1], 16)}-{int(label[2], 16)}', version


def prepare_release(tag, images_dir):
    # Validate the actual resolved configs, identities and all four images before
    # touching OSS. Each variant has its own snapshot of the Buildroot output.
    images = []
    identity = None
    for variant in VARIANTS:
        directory = images_dir / variant
        config = directory / '.config'
        current = release_identity(tag, config, variant)
        if identity is not None and current != identity:
            raise ValueError('Firmware variants must share hardware identity and version')
        identity = current
        lines = config.read_text().splitlines()
        expected = (f'{STORAGE_OPTION}=y' if variant == 'se'
                    else f'# {STORAGE_OPTION} is not set')
        settings = [line for line in lines if line.startswith(STORAGE_OPTION + '=')
                    or line == f'# {STORAGE_OPTION} is not set']
        if settings != [expected]:
            raise ValueError(f'{variant}: resolved storage emulation option is incorrect')
        board, version = identity
        for typ in ('erofs', 'ext4'):
            path = directory / f'rootfs.{typ}'
            if not path.is_file() or not path.stat().st_size:
                raise ValueError(f'Missing or empty {variant} image: {path}')
            with path.open('rb') as stream:
                image_hash = digest(stream)
            images.append((path, f'firmware/{board}/{variant}/{version}.{typ}', image_hash))
    return images


def publish(bucket, tag, images_dir):
    images = prepare_release(tag, images_dir)

    for path, key, image_hash in images:
        with path.open('rb') as stream:
            upload(bucket, key, stream, path.stat().st_size, 'application/octet-stream')
        sidecar = (image_hash + '\n').encode('ascii')
        upload(bucket, key + '.blake3', sidecar, len(sidecar), 'text/plain')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--tag', required=True)
    parser.add_argument('--images-dir', required=True, type=Path)
    args = parser.parse_args()
    region = os.environ['OSS_REGION']
    bucket_name = os.environ['OSS_BUCKET']
    if not re.fullmatch(r'[a-z0-9]+(?:-[a-z0-9]+)+', region):
        raise ValueError('OSS_REGION must be a region ID such as cn-hangzhou')
    auth = oss2.ProviderAuthV4(EnvironmentVariableCredentialsProvider())
    bucket = oss2.Bucket(auth, f'https://oss-{region}.aliyuncs.com', bucket_name, region=region)
    publish(bucket, args.tag, args.images_dir)


if __name__ == '__main__':
    try:
        main()
    except oss2.exceptions.OssError as error:
        # SDK exception strings can include request details; log identifiers only.
        print(f'OSS upload failed: {type(error).__name__}, code={getattr(error, "code", "")}, request_id={getattr(error, "request_id", "")}', file=sys.stderr)
        sys.exit(1)
    except (ValueError, KeyError, OSError) as error:
        print(f'OSS upload failed: {error}', file=sys.stderr)
        sys.exit(1)
