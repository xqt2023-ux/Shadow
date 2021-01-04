import argparse
import datetime
import json

from minio import Minio


### This script should be called in the project root

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='Update runner download url')
    parser.add_argument('--endpoint', type=str, required=True)
    parser.add_argument('--ak', type=str, required=True)
    parser.add_argument('--sk', type=str, required=True)
    parser.add_argument('--bucket', type=str, required=True)
    args = parser.parse_args()

    client = Minio(args.endpoint, args.ak, args.sk)

    with open('cmake/Config.cmake', 'w') as f:
        for obj in client.list_objects(args.bucket, prefix='softwares/runner', recursive=True):
            object_name = obj.object_name
            url = client.presigned_get_object(args.bucket, object_name, expires=datetime.timedelta(days=7))
            f.write('set({}_url "{}")\n'.format(object_name.split('/')[-1], url))
