function claudevpn
     set -l GW (ip route | awk '/default/ {print $3; exit}'); env HTTPS_PROXY=http://$GW:8080 HTTP_PROXY=http://$GW:8080 NO_PROXY=localhost,127.0.0.1,::1 no_proxy=localhost,127.0.0.1,::1 claude --dangerously-skip-permissions $argv; 
end
