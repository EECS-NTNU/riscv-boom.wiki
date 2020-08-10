# version for chisel-testers:
git status
git checkout v4.016 
make clean
autoconf # Create ./configure script
./configure 
make -j8
sudo make install

# version for chipyard
git status
git checkout v4.038 
make clean
autoconf # Create ./configure script
./configure 
make -j8
sudo make install