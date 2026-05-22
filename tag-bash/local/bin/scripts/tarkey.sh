#!/bin/sh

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
    tar --"${out_format}" -cf - "$in_files" "$@" | openssl enc -aes256 -base64 -pbkdf2 -salt > "${out_name}.tar.${out_format}".aes256.base64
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

    compress_format=$(echo "$dec_file" | sed -n 's/.*\.tar\.\([^.]*\)\.aes256\.base64$/\1/p')
    echo "compress format: $compress_format"

    openssl enc -d -aes256 -base64 -pbkdf2 -salt -in "$dec_file" | tar --"$compress_format" -xf - "$@"
}

show_usage() {
    echo "Usage:"
    echo "  Compress:   $(basename "$0") <enc> <out_name> <compress_format> <in_files> [tar_options]"
    echo "  Decompress: $(basename "$0") <dec> <dec_file> [tar_options]"
    echo ""
    echo "Compress format (for enc mode):"
    echo "  zstd, gzip, xz, bzip2, lzip, lzma, lzop, compress"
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
