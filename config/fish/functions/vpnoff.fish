function vpnoff
    set -Ue HTTP_PROXY; set -Ue HTTPS_PROXY
    set -Ue http_proxy; set -Ue https_proxy
    set -Ue NO_PROXY; set -Ue no_proxy
    gsettings set org.gnome.system.proxy mode none
    echo "VPN proxy BAĞLI"
end
