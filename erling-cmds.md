## Remote desktop
vncserver (start tiny vnc server)
ssh -L 5601:127.0.0.1:5901 -C -N -l erling $UNTNU = tunnel on local machine to
the vnc server

vncserver -kill :1

