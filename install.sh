#!/bin/bash

toplevel=`git rev-parse --show-toplevel`
content="$toplevel/content"

# Have module been initialized.
if ! [ -f "$toplevel/go.mod" ]; then
  echo "Initializing Hugo..."
  module=`git config --get remote.origin.url | sed -E 's/https\:\/\///g;s/.git//g'`
  hugo mod init $module
  hugo mod tidy
else
  echo "Checking for updates..."
  hugo mod get -u
fi

# Build
if ! [ -f $toplevel/.hugo_build.lock ]; then
  echo "Creating site..."
  hugo new site . --force
fi

# Check for default config files.
configurations=("hugo.toml" "languages.en.toml" "markup.toml" "menus.en.toml" "params.toml")
for configuration in ${configurations[@]}; do
  if ! [ -f $toplevel/config/_default/$configuration ]; then
    wget https://github.com/nunocoracao/blowfish/releases/latest/download/config-default.zip -O /tmp/config-default.zip
    break
  fi
done

# Create missing default config files.
if [ -f /tmp/config-default.zip ]; then
  echo "Initializing theme configuration files..."
  unzip -n -d $toplevel /tmp/config-default.zip
  rm /tmp/config-default.zip
fi

# Configuration files are organized in the config directory.
if [ -f $toplevel/hugo.toml ]; then
  rm $toplevel/hugo.toml
fi

# Create landing page.
if ! [ -f $content/_index.md ]; then
  hugo new content _index.md
  
  # Change draft
  sed -e "s/draft = true/draft = false/g" -i $content/_index.md

  # Hero
  sed -i "/draft =/a heroCaption = 'InfraVulpes'" $content/_index.md
  sed -i "/draft =/a heroImage = 'images/infravulpes.jpg'" $content/_index.md
  sed -i "/draft =/a heroLead = 'May the Network be with you.'" $content/_index.md

  # Change title
  sed -e "s/title = ''/title = 'Built for humans.'/g" -i $content/_index.md

  # heroButtons
  sed -i "/title =/a [[heroButtons]]" $content/_index.md
  sed -i "/[[heroButtons]]/a url = '/docs/'" $content/_index.md
  sed -i "/[[heroButtons]]/a label = 'Explore the docs'" $content/_index.md
fi

# Create core pages.
cores=("authors" "categories" "docs" "tags")
for core in "${cores[@]}"; do
  if ! [ -f $content/$core/_index.md ]; then
    hugo new $core/_index.md

    # Change draft
    sed -e "s/draft = true/draft = false/g" -i $content/$core/_index.md

    # Fix Documentation title.
    if [ $core == "docs" ]; then
      sed -e "s/Docs/Documentation/g" -i $content/docs/_index.md
    fi
  fi
done
