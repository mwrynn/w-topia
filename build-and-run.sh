#!/bin/sh

./build.sh $1 $2 && ./jzintv --jlp --kbdhackfile=hackfile.cfg -z3 $1/$2.bin | grep -v 'cfg:  Binding'
