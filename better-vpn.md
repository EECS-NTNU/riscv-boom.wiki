# vpn for only specific applications (i.e. vivado)
https://schnouki.net/post/2014/openvpn-for-a-single-application-on-linux/

# create ns
sudo ip netns add ntnuvpn
# create loopback
sudo ip netns exec ntnuvpn ip addr add 127.0.0.1/8 dev lo
sudo ip netns exec ntnuvpn ip link set lo up
sudo ip link add vpn0 type veth peer name eth0vpn1
sudo ip link set vpn0 up
sudo ip link set eth0vpn1 netns ntnuvpn up
sudo ip addr add 10.200.200.1/24 dev vpn0
sudo ip netns exec ntnuvpn ip addr add 10.200.200.2/24 dev eth0vpn1
sudo ip netns exec ntnuvpn ip route add default via 10.200.200.1 dev eth0vpn1
sudo iptables -A INPUT \! -i vpn0 -s 10.200.200.0/24 -j DROP
#for wl adapters:
#sudo iptables -t nat -A POSTROUTING -s 10.200.200.0/24 -o wl+ -j MASQUERADE
#for en adapters:
sudo iptables -t nat -A POSTROUTING -s 10.200.200.0/24 -o en+ -j MASQUERADE
sudo sysctl -q net.ipv4.ip_forward=1
sudo mkdir -p /etc/netns/ntnuvpn
sudo sh -c "echo 'nameserver 8.8.8.8' > /etc/netns/ntnuvpn/resolv.conf"
# activate vpn
sudo ip netns exec ntnuvpn sudo openconnect vpn.ntnu.no


#run vivado in namespace:
# for some reason the path and license file seems to have to be explicit on ubuntu 20.04
sudo --preserve-env=PATH,XILINXD_LICENSE_FILE ip netns exec ntnuvpn vivado
export NTNUVPN="sudo --preserve-env=PATH,XILINXD_LICENSE_FILE ip netns exec ntnuvpn"
# terminal in namespace
sudo --preserve-env=PATH,XILINXD_LICENSE_FILE ip netns exec ntnuvpn bash
su david

#debug:
sudo ip netns exec ntnuvpn ping ntnu.no
sudo ip netns exec ntnuvpn ifconfig
# check license server:
cd ~/Xilinx/Vivado/2018.2/bin/unwrapped/lnx64.o
sudo ip netns exec ntnuvpn ./lmutil lmstat -a
sudo --preserve-env=PATH,XILINXD_LICENSE_FILE ip netns exec ntnuvpn ./lmutil lmstat -a
# check if ip changes with vpn
curl 'https://api.ipify.org?format=json'
sudo ip netns exec ntnuvpn curl 'https://api.ipify.org?format=json'