#!/bin/bash

function make_pyos()
{
	python3 -m venv pyos
}

function enable_pyos()
{
	#chmod +x ./pyos/bin/activate
	source ./pyos/bin/activate
	echo "pyos activated"
	#bash
}
function step1()
{
	#before_reboot()

	sudo apt install git build-essential curl libssl-dev python3-pip python3-venv -y

	#export PYENV_ROOT="$HOME/pyenv"
	#[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
	#eval "$(pyenv init -)"


	sudo apt install libbz2-dev liblz4-dev liblzma-dev python3-tk tk-dev libssl-dev libsqlite3-dev libreadline-dev libffi-dev -y
	
	git clone https://github.com/bkerler/mtkclient
	
	sudo cp mtkclient/Setup/Linux/*.rules /etc/udev/rules.d/
	sudo udevadm control -R && sudo udevadm trigger 
	sudo usermod -aG dialout $USER && sudo usermod -aG plugdev $USER
}


# reboot pc
function step2()
{
	sudo apt install google-android-platform-tools-installer -y
	sudo apt install libfuse-dev -y
	sudo apt install libxcb-cursor0 -y
	
	make_pyos
}
function step3()
{
	enable_pyos

	pip3 install uv
	pwd
	
	cd mtkclient 
	pip3 install -r requirements.txt
	uv sync --frozen
	
	python3 mtk_gui.py
}

set -eu

step1
step2
step3
