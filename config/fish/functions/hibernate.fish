function hibernate --description 'Hibernate the computer (save RAM to disk, power off)'
    sync
    systemctl hibernate $argv
end
