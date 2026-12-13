#!/bin/bash

set -e
OPENSSL_OPTIONS=(-aes128 -pbkdf2 -iter 100000 -salt -md sha256)

do_compress() {
    out_name="$1"
    shift
    out_format="$1"
    shift
    in_files="$1"
    shift

    echo "output: ${out_name}"
    echo "compress format: ${out_format}"
    echo "input files: ${in_files}"
    echo "tar options: $*"

    # default openssl enc -aes256 use `-md sha256`, can use sha512 get more secure and faster
    if [ "$out_format" == "none" ]; then
        tar -cf - "$in_files" "$@" | openssl enc "${OPENSSL_OPTIONS[@]}" > "${out_name}.tar.none.aes128"
    else
        tar --"${out_format}" -cf - "$in_files" "$@" | openssl enc "${OPENSSL_OPTIONS[@]}" > "${out_name}.tar.${out_format}.aes128"
    fi
}

do_decompress() {
    dec_file="$1"
    shift

    if [ ! -f "$dec_file" ];    then
        echo "Error: Input file '$dec_file' not found!"
        exit 1
    fi

    echo "dec file: $dec_file"
    echo "tar options: $*"

    compress_format=$(echo "$dec_file" | sed -n 's/.*\.tar\.\([^.]*\)\.aes128$/\1/p')
    echo "compress format: $compress_format"

    if [ "$compress_format" == "none" ]; then
        openssl enc -d "${OPENSSL_OPTIONS[@]}" -in "$dec_file" | tar -xf - "$@"
    else
        openssl enc -d "${OPENSSL_OPTIONS[@]}" -in "$dec_file" | tar --"$compress_format" -xf - "$@"
    fi
}

show_usage() {
    echo "Usage:"
    echo "  Compress:   $(basename "$0") <enc> <out_name> <compress_format> <in_files> [tar_options]"
    echo "  Decompress: $(basename "$0") <dec> <dec_file> [tar_options]"
    echo ""
    echo "Compress format (for enc mode):"
    echo "  zstd, none, lzop, gzip, xz, bzip2, lzip, lzma, compress"
    echo ""
}

if [ $# -lt 2 ]; then
    show_usage
    exit 1
fi

mode="$1"
shift

case "$mode" in
    enc)
        if [ $# -lt 3 ];    then
            show_usage
            exit 1
        else
            do_compress "$@"
        fi
        ;;
    dec)
        if [ $# -lt 1 ];    then
            show_usage
            exit 1
        else
            do_decompress "$@"
        fi
        ;;
    *)
        show_usage
        exit 1
        ;;
esac
