#!/bin/bash
#based on: https://schnouki.net/post/2014/openvpn-for-a-single-application-on-linux/

set -x
# remove if it exists
sudo ip netns delete ntnuvpn
sudo ip link delete vpn0
set -ex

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
sudo iptables -t nat -A POSTROUTING -s 10.200.200.0/24 -o wl+ -j MASQUERADE
#for en adapters:
#sudo iptables -t nat -A POSTROUTING -s 10.200.200.0/24 -o en+ -j MASQUERADE
sudo sysctl -q net.ipv4.ip_forward=1
sudo mkdir -p /etc/netns/ntnuvpn
sudo sh -c "echo 'nameserver 8.8.8.8' > /etc/netns/ntnuvpn/resolv.conf"
# activate vpn
sudo ip netns exec ntnuvpn sudo openconnect vpn.ntnu.no
