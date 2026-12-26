#!/bin/bash

mkdir -p data/raw

aria2c \
    -c \
    -j 4 \
    -x 4 \
    -s 4 \
    -d data/raw \
    -i data/metadata/fastq_urls.txt
