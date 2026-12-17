#!/bin/bash
# change into the script directory
current_dir=$(dirname "${BASH_SOURCE[0]}")
cd $current_dir && pwd
# set a root directory for the repository, relative to this script
root_dir="$current_dir/.."
xsl_dir="$root_dir/xslt"
# path to XSLT stylesheet relativ to this script
xslt_file="$xsl_dir/tei-title_link-to-authority-files.xsl"
# set input directory
echo "Link tei:title to authority file for all TEI/XML files in an input folder"
# prompt for input folder
read -p "Please enter path to folder with TEI/XML files: " -r input_dir
# prompt for parameters
read -p "Do you want to see verbose messages of the linking process? (y)Yes/(n)No: " choice_verbose
if [ "$choice_verbose" = "y" ]; then
  echo "You will get verbose logging"
  p_verbose="true"
elif [ "$choice_verbose" = "n" ];then
  p_verbose="false"
else
  echo "The input needs to be either 'n' or 'y'"
fi
read -p "Do you want to see periodicals based on their title only? (y)Yes/(n)No: " choice_title
if [ "$choice_title" = "y" ]; then
  echo "You will get verbose logging"
  p_title="true"
elif [ "$choice_title" = "n" ];then
  p_title="false"
else
  echo "The input needs to be either 'n' or 'y'"
fi
# set output relative to input
output_dir="$input_dir/_output/title_linked"

#cd $root_dir # change into root directory
for file in $input_dir/*.TEIP5.xml # iterate over all files in the input directory
do
  filename=$(basename $file)
  echo "Applying XSLT to $filename"
  saxon -s:"$file" -xsl:$xslt_file \
    -o:"$output_dir/$filename" \
    -warnings:"silent" \
    p_verbose=$p_verbose \
    p_debug=false \
    p_stand-alone=true \
    p_local-authority='oape'\
    p_ignore-existing-refs=false \
    p_link-matches-based-on-title-only=$p_title \
    2> >(tee -a "$output_dir/link_messages.txt" >&2)
  echo "~~~~~~"
done