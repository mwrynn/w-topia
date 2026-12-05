#!/bin/bash

#tried but couldn't get it to work if I told it to use another dir, so I copy it here
cp -R $1/* .

./build-and-run.sh . w-topia
