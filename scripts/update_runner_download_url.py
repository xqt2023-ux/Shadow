import argparse
import json


### This script should be called in the project root
### python scripts/update_runner_download_url.py -l response.list

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='Update runner download url')
    parser.add_argument('--list', '-l', required=True, help='The response list of mc share')
    args = parser.parse_args()

    url_map = {}
    with open(args.list, 'r') as f:
        for line in f.readlines():
            json_line = json.loads(line.strip())
            if json_line['status'] == 'success':
                url_map[json_line['url'].split('/')[-1]] = json_line['share']

    with open('cmake/Config.cmake', 'w') as f:
        for key, url in url_map.items():
            f.write('set({}_url "{}")\n'.format(key, url))
