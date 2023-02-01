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
    parser.add_argument('--region', type=str, required=True)
    parser.add_argument('--bucket', type=str, required=True)
    parser.add_argument('--object', type=str, required=True)
    args = parser.parse_args()

    endpoints = args.endpoint.split('|')
    regions = args.region.split('|')

    extra_endpoints, extra_regions = [], []
    for endpoint, region in zip(endpoints, regions):
        try:
            client = Minio(endpoint, args.ak, args.sk, region=region, secure=False)
            response = client.get_object(args.bucket, 'softwares/config/load.json')
            extra_endpoints = json.loads(response.data)['s3_endpoints']
            extra_regions = ['us-east-1'] * len(extra_endpoints)
            break
        except:
            continue

    url_map = {}
    for endpoint, region in zip(extra_endpoints + endpoints, extra_regions + regions):
        try:
            client = Minio(endpoint, args.ak, args.sk, region=region, secure=False)
            for name in args.object.split('|'):
                url = client.presigned_get_object(args.bucket, f'softwares/runner/{name}', expires=datetime.timedelta(days=7))
                if name in url_map:
                    url_map[name].append(url)
                else:
                    url_map[name] = [url]
        except:
            continue

    with open('cmake/Config.cmake', 'w') as f:
        for name, urls in url_map.items():
            f.write('set({}_url "{}")\n'.format(name, ';'.join(urls)))
