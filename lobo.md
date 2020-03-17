ssh davidcme@lobo.idi.ntnu.no
cd ~
mkdir git
cd git
# fails:
# git clone https://github.com/EECS-NTNU/chipyard.git
# git version seems a bit old... - doesn't work via https
# force git to use git:// instaed of https://
git config --global url."git://github".insteadOf https://github

git clone https://github.com/EECS-NTNU/chipyard.git
cd chipyard/
git checkout origin/LSC-dev
./scripts/init-submodules-no-riscv-tools.sh
# git seems to be a bit old (version 1.7.1 - 10 years...)
