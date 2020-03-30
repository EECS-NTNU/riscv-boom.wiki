#!/bin/bash

set -ex

sudo --preserve-env=PATH,XILINXD_LICENSE_FILE ip netns exec ntnuvpn bash  -c "su $USER"