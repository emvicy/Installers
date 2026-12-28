#!/bin/bash

# https://emvicy.com/3.x/installation
# requires
# - git
# - ddev
# - docker
#-----------------------------------------------------------------------------------------------------------------------
# usage
#     bash <(curl -s https://emvicy.com/Installers/Emvicy_3.x_ddev.sh)
#-----------------------------------------------------------------------------------------------------------------------
clear;

sEmvicyBranch="3.x";
#-----------------------------------------------------------------------------------------------------------------------

# Module Name
read -p "Emvicy$sEmvicyBranch primary Module Name (Foo): " sModuleName;
if [[ -z $sModuleName ]]; then sModuleName="Foo"; fi;
if [[ $sModuleName =~ [^[:alpha:]] ]]; then
    echo -e "The Module Name contains non-alpha characters.\nAbort.\n\n";
    exit;
fi

# Project Name
read -p "Emvicy$sEmvicyBranch Project Name (Emvicy_$sEmvicyBranch_$sModuleName): " sProjectName;
if [[ -z $sProjectName ]]; then sProjectName="Emvicy_$sEmvicyBranch_$sModuleName"; fi;

# strtolower, ucfirst
sModuleName=${sModuleName,,};
sModuleName=${sModuleName^};

#-----------------------------------------------------------------------------------------------------------------------

xGit=`type -p git`;
xDdev=`type -p ddev`;

#-----------------------------------------------------------------------------------------------------------------------
echo "Module Name is: $sModuleName";
echo "Project Name is: $sProjectName";
echo "Starting Installation Process.";

## clone emvicy
$xGit clone --branch $sEmvicyBranch https://github.com/Emvicy/Emvicy.git "$sProjectName";

## prepare ddev
cd "$sProjectName/";
$xDdev config --project-type=php --docroot=public --webserver-type=apache-fpm --php-version=8.5
$xDdev add-on get ddev/ddev-phpmyadmin;
$xDdev add-on get ddev/ddev-cron;

# run ddev
$xDdev start;

## install a primary module named "$sModuleName"
$xDdev exec "php emvicy";
$xDdev exec "php emvicy make:module $sModuleName primary";
$xDdev exec "php emvicy";

#-----------------------------------------------------------------------------------------------------------------------
## install further modules

echo "install modules via git...";
cd modules/;

$xGit clone --branch 3.x https://github.com/emvicy/Email.git Email;
$xGit clone --branch 1.x https://github.com/emvicy/Idolon.git Idolon;
$xGit clone --branch 3.x https://github.com/emvicy/OpenApi.git OpenApi;
$xGit clone --branch 3.x https://github.com/emvicy/Paginator.git Paginator;
$xGit clone --branch 1.x https://github.com/emvicy/Phormix.git Phormix;
$xGit clone --branch 3.x https://github.com/emvicy/Ws.git Ws;

cd ../;
$xDdev exec "php emvicy";

#-----------------------------------------------------------------------------------------------------------------------
# done
$xDdev describe;