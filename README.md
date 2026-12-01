
---------------------------------------------------------------------------------------
--    simple lua script for boxing up comments all pretty (example: THIS README!)    --
--                                                                                   --
--                 prerequisites: have git and lua already installed                 --
-- (maybe i should make a 'standalone' version, with like, an installer and stuff...)--
---------------------------------------------------------------------------------------

***********************************************************************************
*                      install instructions on Windows/Linux:                     *
***********************************************************************************

-Open up a terminal (i.e. Powershell on Windows) and run the following commands:
>cd <folder_you_want_to_install_to>
>git clone https://github.com/EricMLynn/commentWrapper
>cd commentWrapper
>git clone https://github.com/EricMLynn/LuaUtilsE


usage: 
lua path\to\commentWrapper.lua [OPTIONS] [TARGETS]

TARGETS must be a space-separated list of files you want the script to change 
or a directory in which you want all files' comments wrapped


OPTIONS:

--startingLine:x

--endingLine:y

--commentDelimiter:x            where x is your comment delimiter (i.e. --commentDelimiter:# for python, --commentDelimiter:-- for lua. defaults to lua comments)
  
--config:x                      where x is a configuration file for this program (example included in this package, its pretty simple). any other explicitly called flags supercede this config tho

--signature:x                   where x is a comment you want to leave after endingLine








