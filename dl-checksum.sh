#!/usr/bin/env sh
set -e
MIRROR=https://www.apache.org/dist/flink

dl()
{
    local ver=$1
    local scala_ver=$2
    # https://downloads.apache.org/flink/flink-1.16.1/flink-1.16.1-bin-scala_2.12.tgz.sha512
    local url=$MIRROR/flink-${ver}/flink-${ver}-bin-scala_${scala_ver}.tgz.sha512
    local sum
    sum=$(curl -fsSL --proto '=https' --tlsv1.2 "$url" | awk '{print $1}')
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{128}$'
    then
        echo "bad or missing checksum from $url: '$sum'" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    '%s': sha512:%s\n" "$scala_ver" "$sum"
}

dl_ver() {
    local ver=$1
    local scala_ver=${2:-2.12}
    printf "  '%s':\n" "$ver"
    dl "$ver" "$scala_ver"
}

for v in "${@:-2.3.0}"; do
    dl_ver "$v"
done
