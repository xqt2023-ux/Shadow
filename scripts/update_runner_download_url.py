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

    endpoints = args.endpoint.split('|')

    url_map = {}
    for n, endpoint in enumerate(endpoints):
        try:
            client = Minio(endpoint, args.ak, args.sk, secure=n == len(endpoints) - 1)
            for obj in client.list_objects(args.bucket, prefix='softwares/runner', recursive=True):
                object_name = obj.object_name
                name = object_name.split('/')[-1]
                if '.' in name: continue
                url = client.presigned_get_object(args.bucket, object_name, expires=datetime.timedelta(days=7))
                if name in url_map:
                    url_map[name].append(url)
                else:
                    url_map[name] = [url]
        except:
            continue

    with open('cmake/Config.cmake', 'w') as f:
        for name, urls in url_map.items():
            f.write('set({}_url "{}")\n'.format(name, ';'.join(urls)))
