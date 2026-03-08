#!/usr/bin/env bash
###
### SCRIPTNAME - VERSIONTAG - [ options ] build files, and install clients using vmtesttool
###
###	-h | --help		display this message and exit
###	-v | --verbose		run the script verbosely ( for debugging purposes ) 
###	-c | --configfile	specify path to the vmconfig.json file for the testing
###	-s | --state		specify a valid state to use to drive the tests
###	-t | --testtype		specify the test type directory to download and cusotmize
###	-d | --directory	specify the directory to build the test bootstrap files in
###	-a | --action		specify an action to perform ( default is to download and build only)
###	-r | --rsakeyfile	specify the ssh key file to use for the vmconfig.json file
###

display_help () {

  scriptcmd="$0"
  script=$( basename "$scriptcmd" )			&& export scriptname
  versiontag="0.5.0"					&& export versiontag
  label=$( echo "$script" | awk -F"." '{print$1}' )	&& export label
  startdir=$( ls -Ld "$PWD" ) 				&& export startdir

  cat "$scriptcmd" | grep -E -i '^###' | sed  's/^###//g' | \
  sed "s/SCRIPTNAME/$script/g" | \
  sed "s#BASEDIR#$startdir#g"  | \
  sed "s#VERSIONTAG#$versiontag#g"
  exit 0

}

initialize_variables () {

  ${verboseflag}
  spacer="    "					 					&& export spacer
  scriptcmd="$0"
  base=$( dirname "$scriptcmd" )					&& export basedir
  script=$( basename "$scriptcmd" ) 				&& export scriptname
  label=$( echo "$script" | awk -F"." '{print$1}' )	&& export label
  startdir=$( ls -Ld "$PWD" ) 						&& export startdir
  
  datestamp=$( date +%Y%m%d )						&& export datestamp
  timestamp=$( date +%H%M )							&& export timestamp
  timetag="$datestamp.$timestamp"					&& export timetag

  bindir=$(cd "$base"/..; echo "$PWD"/bin )			&& export bindir
  cfgdir=$(cd "$base"/..; echo "$PWD"/cfg )			&& export cfgdir

  defaultvardir="/tmp/$label.$datestamp.$timestamp"	&& export defaultvardir
  targetvardir=${builddir:-"$defaultvardir"}		&& export targetvardir
  targettest=${testtype:-"helloworld"}				&& export targettest
  targetaction=${actiontaken:-"download"}			&& export targetaction
  targetstate=${statename:-"maestrovm"}				&& export targetstate

        
}

initialize_environment () {

  ${verboseflag}

  [ -d "$targetvardir" ] && {
	mv "$targetvardir" "$targetvardir".orig
	rm -rf "$targetvardir".orig
  }
  mkdir -p "$targetvardir"

}

complain_and_exit() {

  ${verboseflag}

  exitvalue=$1
  shift
  exitmessage="$@"

  echo "ISSUEFOUND: ${exitmessage}"
  echo "EXITING: $exitvalue"
  exit "$exitvalue"

}

while getopts "hvc:s:t:a:d:r:" options;
do
    case "${options}" in
      h) display_help;;
      v) verboseflag='set -x'		&& export verboseflag ;;
      c) configfile=${OPTARG}		&& export configfile ;;
      s) statename=${OPTARG}		&& export statename ;;
      t) testtype=${OPTARG}			&& export testtype ;;
      a) actiontaken=${OPTARG}		&& export actiontaken ;;
      d) builddir=${OPTARG}			&& export builddir ;;
      r) rsakeyfile=${OPTARG}		&& export rsakeyfile ;;
      *) display_help;;
    esac
done
shift $((OPTIND-1))

main_logic () { 

  initialize_variables
  initialize_environment

}

main_logic
