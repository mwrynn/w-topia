#!/bin/sh
dir=$1
name=$2

./intybasic --jlp ${dir}/${name}.bas ${dir}/${name}.asm
./as1600 -o ${dir}/${name}.bin -l ${dir}/${name}.lst ${dir}/${name}.asm
