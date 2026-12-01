local fileWrapper = require("LuaUtilsE.fileWrapper")
local getInput = require("LuaUtilsE.getInput")

local flags = {}
local targets = {}

--strip the dashes off the command line arguments, check for some bat formatting on flags
for _,argument in ipairs(arg) do
  if  ((string.sub(argument, 1, 1) == "-") and not(string.sub(argument,2,2) == "-")) then
    print("arguments require two dashes!")
    os.exit(1)
  elseif ((string.sub(argument,1,1) == "-") and (string.sub(argument, 2, 2) == "-")) then 
    flags[#flags + 1] = string.sub(argument, 3)
  else
    targets[#targets + 1] = argument
  end
end

if #targets < 1 then
  print("you gotta give me some target files to mess with!")
  os.exit(1)
end

if #targets > 1 then
  print("dont support multiple targets yet")
  os.exit(1)
end

local config = {
["startingLine"] = 1, 
["endingLine"] = 1, 
["commentDelimiter"] = "--", 
["signature"] = nil,
["width"] = nil,
["align"] = "center"
}

local configFile = getInput.getParam(flags, "config")

for _,flag in ipairs(flags) do
  isFlagValid = false
  flagName = string.sub(1, string.find(flag, ":") - 1)
  for possibleFlag,_ in ipairs(config) do
    if flagName == possibleFlag then
	  isFlagValid = true
	end
  end
  if (not isFlagValid) and (not flag == "config") then
    print("did not recognize flag " .. flag)
    print("\nsee README.md for options")
    os.exit(1)
  end
end

if configFile then
  configFileTable = fileWrapper.getFileAsTable(configFile)
  for possibleFlag,_ in ipairs(config) do
    currentParam = getInput.getParam(configFileTable, possibleFlag)
    if currentParam then
      config[string.sub(possibleFlag, 1, string.find(possibleFlag,":"))] = currentParam
	else
	  print("in config file " .. configFile .. " param " .. possibleFlag .. " not found. Continuing anyway")
    end
  end
end

for _,flag in ipairs(flags) do
  flagCutoff = string.find(flag,":")
  config[string.sub(flag, 1, flagCutoff - 1)] = string.sub(flag, flagCutoff + 1, #flag)
end

local startLine = tonumber(config["startingLine"])
local endLine = tonumber(config["endingLine"])

if(string.find(config["commentDelimiter"], [[\]])) then
  print("what did i tell you about those pesky backslashes??")
  os.exit(1)
end

if #config["commentDelimiter"] > 2 then
  print("surely you're not working with a lang that uses THAT for comments?")
  os.exit(1)
end

if(config["signature"] == "") then
  config["signature"] = nil
end

if(config["width"] == "") then
  config["width"] = nil
end

if not ((config["align"] == "left") or (config["align"] == "right") or (config["align"] == "center") ) then
  print("align not set, defaulting to center")
  config["align"] = "center"
end

--TODO: add functionality for ignore and recursive

for _,target in ipairs(targets) do
  
  currentTargetTable = fileWrapper.getFileAsTable(target)
  
  if endLine > #currentTargetTable then
    print("target " .. target .. " does not have " .. tostring(endlines) .. " number of lines" )
	os.exit(1)
  end
  
  local longestLineLen = 0
  local longestLineIndex = 0

  --insert a blank line and the signature, if it's there
  if config["signature"] then
    table.insert(currentTargetTable, endLine+1, "")
	table.insert(currentTargetTable, endLine+2, config["signature"])
	endLine = endLine + 2
  end
  
  --find longest line in the file
  for i = startLine, endLine do
    if #currentTargetTable[i] > longestLineLen then
	  longestLineLen = #currentTargetTable[i]
	  longestLineIndex = i
	end
  end 
  
  
  --for loop for comment-wrapping each individual line
  for i = startLine, endLine do
  
    --find out if first 1-2 characters of the line are denoting it as a comment
    startsWithDelim = true
	for j = 1, #config["commentDelimiter"] do
	  if not (string.sub(currentTargetTable[i], j, j) == string.sub(config["commentDelimiter"], j, j)) then
	    startsWithDelim = false
      end
	end
	
	--edit comment delims out of line, since we're gonna wrap them all in comments anyway
	if startsWithDelim then
	  currentTargetTable[i] = string.sub(currentTargetTable[i], #config["commentDelimiter"] + 1, #currentTargetTable[i])
	end
  
  
    local diff = longestLineLen - #currentTargetTable[i]
	local numPrefixSpaces = (diff//2) + 1 -- this is apparently the syntax for integer division, rounding down
	local numPostfixSpaces = (diff - numPrefixSpaces) +2
	
	local newChars = {}
	
	for j = 1, #config["commentDelimiter"] do
	  newChars[#newChars + 1] = string.sub(config["commentDelimiter"], j, j)
	end
	
	for j = 1, numPrefixSpaces do
	  newChars[#newChars + 1] = " "
	end
	
	for j = 1, #currentTargetTable[i] do
	  newChars[#newChars + 1] = string.sub(currentTargetTable[i], j, j)
	end
	
	for j = 1, numPostfixSpaces do 
	  newChars[#newChars + 1] = " "
	end
	
	for j = 1, #config["commentDelimiter"] do
	  newChars[#newChars + 1] = string.sub(config["commentDelimiter"], j, j)
	end
	
	currentTargetTable[i] = table.concat(newChars)
  end

  --wrap the commented section with a full line of the comment delimiter
  --(the "top" and "bottom" of the comment box)
  local charToWrite = string.sub(config["commentDelimiter"], 1, 1)
  local lineToAppend = {}
  for j = 1, #currentTargetTable[longestLineIndex] do
    lineToAppend[#lineToAppend + 1] = charToWrite
  end
  local lineToAppendAsString = table.concat(lineToAppend)  
  table.insert(currentTargetTable, startLine, lineToAppendAsString)
  table.insert(currentTargetTable, endLine + 2, lineToAppendAsString)
  
  fileWrapper.writeTableToFile(currentTargetTable, target)
  
end