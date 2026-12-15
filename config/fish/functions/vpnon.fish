function vpnon
    set -l GW (ip route | awk '/default/ {print $3; exit}')
    set -Ux HTTP_PROXY http://$GW:8080
    set -Ux HTTPS_PROXY http://$GW:8080
    set -Ux http_proxy http://$GW:8080
    set -Ux https_proxy http://$GW:8080
    set -Ux NO_PROXY localhost,127.0.0.1,::1
    set -Ux no_proxy localhost,127.0.0.1,::1
    gsettings set org.gnome.system.proxy mode manual
    gsettings set org.gnome.system.proxy.http host $GW
    gsettings set org.gnome.system.proxy.http port 8080
    gsettings set org.gnome.system.proxy.https host $GW
    gsettings set org.gnome.system.proxy.https port 8080
    gsettings set org.gnome.system.proxy ignore-hosts "['localhost', '127.0.0.0/8', '::1']"
    echo "VPN proxy AÇIQ: $GW:8080"
end
