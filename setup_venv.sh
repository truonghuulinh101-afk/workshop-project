#!/usr/bin/env bash

env_name=.venv

python3 -m venv $env_name
source $env_name/bin/activate
python -m ensurepip --upgrade || true
python -m pip install --upgrade pip
python -m pip install -r requirements.txt

echo "Done. Virtual environment '$env_name' created and dependencies installed. Use 'source $env_name/bin/activate' to activate."