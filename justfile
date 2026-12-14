#Show this list
default:
    @just --list

#Updated lockfile via tack and wallpaper via nix flake update
update:
   tack update
   nix flake update

#Switch to new generation
switch:
    nh os switch

#Commit lockfiles
commit-lockfiles:
    git add flake.lock
    git add .tack/pins.lock.json
    git commit -m "updated lcokfile {{datetime("%Y-%m-%dT%H_%M_%S")}}"