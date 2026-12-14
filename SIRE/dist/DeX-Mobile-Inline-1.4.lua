--[[
	Dex++
	Version 2.2
	
	Developed by Chillz
	
	Dex++ is a revival of Moon's Dex, made to fulfill Moon's Dex prophecy.
]]

local selection
local nodes = {}

local oldgame = game
local game = workspace.Parent

cloneref = cloneref or function(ref)
	if not getreg then return ref end
	
	local InstanceList
	
	local a = Instance.new("Part")
	for _, c in pairs(getreg()) do
		if type(c) == "table" and #c then
			if rawget(c, "__mode") == "kvs" then
				for d, e in pairs(c) do
					if e == a then
						InstanceList = c
						break
					end
				end
			end
		end
	end
	local f = {}
	function f.invalidate(g)
		if not InstanceList then
			return
		end
		for b, c in pairs(InstanceList) do
			if c == g then
				InstanceList[b] = nil
				return g
			end
		end
	end
	return f.invalidate
end

local EmbeddedModules = {
["Properties"] = function()
--[[
	Properties App Module
	
	The main properties interface
]]

-- Common Locals
local Main,Lib,Apps,Settings -- Main Containers
local Explorer, Properties, ScriptViewer, Notebook -- Major Apps
local API,RMD,env,service,plr,create,createSimple -- Main Locals

local function initDeps(data)
	Main = data.Main
	Lib = data.Lib
	Apps = data.Apps
	Settings = data.Settings

	API = data.API
	RMD = data.RMD
	env = data.env
	service = data.service
	plr = data.plr
	create = data.create
	createSimple = data.createSimple
end

local function initAfterMain()
	Explorer = Apps.Explorer
	Properties = Apps.Properties
	ScriptViewer = Apps.ScriptViewer
	Notebook = Apps.Notebook
end

local function main()
	local Properties = {}

	local window, toolBar, propsFrame
	local scrollV, scrollH
	local categoryOrder
	local props,viewList,expanded,indexableProps,propEntries,autoUpdateObjs = {},{},{},{},{},{}
	local inputBox,inputTextBox,inputProp
	local checkboxes,propCons = {},{}
	local table,string = table,string
	local getPropChangedSignal = game.GetPropertyChangedSignal
	local getAttributeChangedSignal = game.GetAttributeChangedSignal
	local isa = game.IsA
	local getAttribute = game.GetAttribute
	local setAttribute = game.SetAttribute

	Properties.GuiElems = {}
	Properties.Index = 0
	Properties.ViewWidth = 0
	Properties.MinInputWidth = 100
	Properties.EntryIndent = 16
	Properties.EntryOffset = 4
	Properties.NameWidthCache = {}
	Properties.SubPropCache = {}
	Properties.ClassLists = {}
	Properties.SearchText = ""

	Properties.AddAttributeProp = {Category = "Attributes", Class = "", Name = "", SpecialRow = "AddAttribute", Tags = {}}
	Properties.SoundPreviewProp = {Category = "Data", ValueType = {Name = "SoundPlayer"}, Class = "Sound", Name = "Preview", Tags = {}}

	Properties.IgnoreProps = {
		["DataModel"] = {
			["PrivateServerId"] = true,
			["PrivateServerOwnerId"] = true,
			["VIPServerId"] = true,
			["VIPServerOwnerId"] = true
		}
	}

	Properties.ExpandableTypes = {
		["Vector2"] = true,
		["Vector3"] = true,
		["UDim"] = true,
		["UDim2"] = true,
		["CFrame"] = true,
		["Rect"] = true,
		["PhysicalProperties"] = true,
		["Ray"] = true,
		["NumberRange"] = true,
		["Faces"] = true,
		["Axes"] = true,
	}

	Properties.ExpandableProps = {
		["Sound.SoundId"] = true
	}

	Properties.CollapsedCategories = {
		["Surface Inputs"] = true,
		["Surface"] = true
	}

	Properties.ConflictSubProps = {
		["Vector2"] = {"X","Y"},
		["Vector3"] = {"X","Y","Z"},
		["UDim"] = {"Scale","Offset"},
		["UDim2"] = {"X","X.Scale","X.Offset","Y","Y.Scale","Y.Offset"},
		["CFrame"] = {"Position","Position.X","Position.Y","Position.Z",
			"RightVector","RightVector.X","RightVector.Y","RightVector.Z",
			"UpVector","UpVector.X","UpVector.Y","UpVector.Z",
			"LookVector","LookVector.X","LookVector.Y","LookVector.Z"},
		["Rect"] = {"Min.X","Min.Y","Max.X","Max.Y"},
		["PhysicalProperties"] = {"Density","Elasticity","ElasticityWeight","Friction","FrictionWeight"},
		["Ray"] = {"Origin","Origin.X","Origin.Y","Origin.Z","Direction","Direction.X","Direction.Y","Direction.Z"},
		["NumberRange"] = {"Min","Max"},
		["Faces"] = {"Back","Bottom","Front","Left","Right","Top"},
		["Axes"] = {"X","Y","Z"}
	}

	Properties.ConflictIgnore = {
		["BasePart"] = {
			["ResizableFaces"] = true
		}
	}

	Properties.RoundableTypes = {
		["float"] = true,
		["double"] = true,
		["Color3"] = true,
		["UDim"] = true,
		["UDim2"] = true,
		["Vector2"] = true,
		["Vector3"] = true,
		["NumberRange"] = true,
		["Rect"] = true,
		["NumberSequence"] = true,
		["ColorSequence"] = true,
		["Ray"] = true,
		["CFrame"] = true
	}

	Properties.TypeNameConvert = {
		["number"] = "double",
		["boolean"] = "bool"
	}

	Properties.ToNumberTypes = {
		["int"] = true,
		["int64"] = true,
		["float"] = true,
		["double"] = true
	}

	Properties.DefaultPropValue = {
		string = "",
		bool = false,
		double = 0,
		UDim = UDim.new(0,0),
		UDim2 = UDim2.new(0,0,0,0),
		BrickColor = BrickColor.new("Medium stone grey"),
		Color3 = Color3.new(1,1,1),
		Vector2 = Vector2.new(0,0),
		Vector3 = Vector3.new(0,0,0),
		NumberSequence = NumberSequence.new(1),
		ColorSequence = ColorSequence.new(Color3.new(1,1,1)),
		NumberRange = NumberRange.new(0),
		Rect = Rect.new(0,0,0,0)
	}

	Properties.AllowedAttributeTypes = {"string","boolean","number","UDim","UDim2","BrickColor","Color3","Vector2","Vector3","NumberSequence","ColorSequence","NumberRange","Rect"}

	Properties.StringToValue = function(prop,str)
		local typeData = prop.ValueType
		local typeName = typeData.Name

		if typeName == "string" or typeName == "Content" then
			return str
		elseif Properties.ToNumberTypes[typeName] then
			return tonumber(str)
		elseif typeName == "Vector2" then
			local vals = str:split(",")
			local x,y = tonumber(vals[1]),tonumber(vals[2])
			if x and y and #vals >= 2 then return Vector2.new(x,y) end
		elseif typeName == "Vector3" then
			local vals = str:split(",")
			local x,y,z = tonumber(vals[1]),tonumber(vals[2]),tonumber(vals[3])
			if x and y and z and #vals >= 3 then return Vector3.new(x,y,z) end
		elseif typeName == "UDim" then
			local vals = str:split(",")
			local scale,offset = tonumber(vals[1]),tonumber(vals[2])
			if scale and offset and #vals >= 2 then return UDim.new(scale,offset) end
		elseif typeName == "UDim2" then
			local vals = str:gsub("[{}]",""):split(",")
			local xScale,xOffset,yScale,yOffset = tonumber(vals[1]),tonumber(vals[2]),tonumber(vals[3]),tonumber(vals[4])
			if xScale and xOffset and yScale and yOffset and #vals >= 4 then return UDim2.new(xScale,xOffset,yScale,yOffset) end
		elseif typeName == "CFrame" then
			local vals = str:split(",")
			local s,result = pcall(CFrame.new,unpack(vals))
			if s and #vals >= 12 then return result end
		elseif typeName == "Rect" then
			local vals = str:split(",")
			local s,result = pcall(Rect.new,unpack(vals))
			if s and #vals >= 4 then return result end
		elseif typeName == "Ray" then
			local vals = str:gsub("[{}]",""):split(",")
			local s,origin = pcall(Vector3.new,unpack(vals,1,3))
			local s2,direction = pcall(Vector3.new,unpack(vals,4,6))
			if s and s2 and #vals >= 6 then return Ray.new(origin,direction) end
		elseif typeName == "NumberRange" then
			local vals = str:split(",")
			local s,result = pcall(NumberRange.new,unpack(vals))
			if s and #vals >= 1 then return result end
		elseif typeName == "Color3" then
			local vals = str:gsub("[{}]",""):split(",")
			local s,result = pcall(Color3.fromRGB,unpack(vals))
			if s and #vals >= 3 then return result end
		end

		return nil
	end

	Properties.ValueToString = function(prop,val)
		local typeData = prop.ValueType
		local typeName = typeData.Name

		if typeName == "Color3" then
			return Lib.ColorToBytes(val)
		elseif typeName == "NumberRange" then
			return val.Min..", "..val.Max
		end

		return tostring(val)
	end

	Properties.GetIndexableProps = function(obj,classData)
		if not Main.Elevated then
			if not pcall(function() return obj.ClassName end) then return nil end
		end

		local ignoreProps = Properties.IgnoreProps[classData.Name] or {}

		local result = {}
		local count = 1
		local props = classData.Properties
		for i = 1,#props do
			local prop = props[i]
			if not ignoreProps[prop.Name] then
				local s = pcall(function() return obj[prop.Name] end)
				if s then
					result[count] = prop
					count = count + 1
				end
			end
		end

		return result
	end

	Properties.FindFirstObjWhichIsA = function(class)
		local classList = Properties.ClassLists[class] or {}
		if classList and #classList > 0 then
			return classList[1]
		end

		return nil
	end

	Properties.ComputeConflicts = function(p)
		local maxConflictCheck = Settings.Properties.MaxConflictCheck
		local sList = Explorer.Selection.List
		local classLists = Properties.ClassLists
		local stringSplit = string.split
		local t_clear = table.clear
		local conflictIgnore = Properties.ConflictIgnore
		local conflictMap = {}
		local propList = p and {p} or props

		if p then
			local gName = p.Class.."."..p.Name
			autoUpdateObjs[gName] = nil
			local subProps = Properties.ConflictSubProps[p.ValueType.Name] or {}
			for i = 1,#subProps do
				autoUpdateObjs[gName.."."..subProps[i]] = nil
			end
		else
			table.clear(autoUpdateObjs)
		end

		if #sList > 0 then
			for i = 1,#propList do
				local prop = propList[i]
				local propName,propClass = prop.Name,prop.Class
				local typeData = prop.RootType or prop.ValueType
				local typeName = typeData.Name
				local attributeName = prop.AttributeName
				local gName = propClass.."."..propName

				local checked = 0
				local subProps = Properties.ConflictSubProps[typeName] or {}
				local subPropCount = #subProps
				local toCheck = subPropCount + 1
				local conflictsFound = 0
				local indexNames = {}
				local ignored = conflictIgnore[propClass] and conflictIgnore[propClass][propName]
				local truthyCheck = (typeName == "PhysicalProperties")
				local isAttribute = prop.IsAttribute
				local isMultiType = prop.MultiType

				t_clear(conflictMap)

				if not isMultiType then
					local firstVal,firstObj,firstSet
					local classList = classLists[prop.Class] or {}
					for c = 1,#classList do
						local obj = classList[c]
						if not firstSet then
							if isAttribute then
								firstVal = getAttribute(obj,attributeName)
								if firstVal ~= nil then
									firstObj = obj
									firstSet = true
								end
							else
								firstVal = obj[propName]
								firstObj = obj
								firstSet = true
							end
							if ignored then break end
						else
							local propVal,skip
							if isAttribute then
								propVal = getAttribute(obj,attributeName)
								if propVal == nil then skip = true end
							else
								propVal = obj[propName]
							end

							if not skip then
								if not conflictMap[1] then
									if truthyCheck then
										if (firstVal and true or false) ~= (propVal and true or false) then
											conflictMap[1] = true
											conflictsFound = conflictsFound + 1
										end
									elseif firstVal ~= propVal then
										conflictMap[1] = true
										conflictsFound = conflictsFound + 1
									end
								end

								if subPropCount > 0 then
									for sPropInd = 1,subPropCount do
										local indexes = indexNames[sPropInd]
										if not indexes then indexes = stringSplit(subProps[sPropInd],".") indexNames[sPropInd] = indexes end

										local firstValSub = firstVal
										local propValSub = propVal

										for j = 1,#indexes do
											if not firstValSub or not propValSub then break end -- PhysicalProperties
											local indexName = indexes[j]
											firstValSub = firstValSub[indexName]
											propValSub = propValSub[indexName]
										end

										local mapInd = sPropInd + 1
										if not conflictMap[mapInd] and firstValSub ~= propValSub then
											conflictMap[mapInd] = true
											conflictsFound = conflictsFound + 1
										end
									end
								end

								if conflictsFound == toCheck then break end
							end
						end

						checked = checked + 1
						if checked == maxConflictCheck then break end
					end

					if not conflictMap[1] then autoUpdateObjs[gName] = firstObj end
					for sPropInd = 1,subPropCount do
						if not conflictMap[sPropInd+1] then
							autoUpdateObjs[gName.."."..subProps[sPropInd]] = firstObj
						end
					end
				end
			end
		end

		if p then
			Properties.Refresh()
		end
	end

	-- Fetches the properties to be displayed based on the explorer selection
	Properties.ShowExplorerProps = function()
		local maxConflictCheck = Settings.Properties.MaxConflictCheck
		local sList = Explorer.Selection.List
		local foundClasses = {}
		local propCount = 1
		local elevated = Main.Elevated
		local showDeprecated,showHidden = Settings.Properties.ShowDeprecated,Settings.Properties.ShowHidden
		local Classes = API.Classes
		local classLists = {}
		local lower = string.lower
		local RMDCustomOrders = RMD.PropertyOrders
		local getAttributes = game.GetAttributes
		local maxAttrs = Settings.Properties.MaxAttributes
		local showingAttrs = Settings.Properties.ShowAttributes
		local foundAttrs = {}
		local attrCount = 0
		local typeof = typeof
		local typeNameConvert = Properties.TypeNameConvert

		table.clear(props)

		for i = 1,#sList do
			local node = sList[i]
			local obj = node.Obj
			local class = node.Class
			if not class then class = obj.ClassName node.Class = class end

			local apiClass = Classes[class]
			while apiClass do
				local APIClassName = apiClass.Name
				if not foundClasses[APIClassName] then
					local apiProps = indexableProps[APIClassName]
					if not apiProps then apiProps = Properties.GetIndexableProps(obj,apiClass) indexableProps[APIClassName] = apiProps end

					for i = 1,#apiProps do
						local prop = apiProps[i]
						local tags = prop.Tags
						if (not tags.Deprecated or showDeprecated) and (not tags.Hidden or showHidden) then
							props[propCount] = prop
							propCount = propCount + 1
						end
					end
					foundClasses[APIClassName] = true
				end

				local classList = classLists[APIClassName]
				if not classList then classList = {} classLists[APIClassName] = classList end
				classList[#classList+1] = obj

				apiClass = apiClass.Superclass
			end

			if showingAttrs and attrCount < maxAttrs then
				local attrs = getAttributes(obj)
				for name,val in pairs(attrs) do
					local typ = typeof(val)
					if not foundAttrs[name] then
						local category = (typ == "Instance" and "Class") or (typ == "EnumItem" and "Enum") or "Other"
						local valType = {Name = typeNameConvert[typ] or typ, Category = category}
						local attrProp = {IsAttribute = true, Name = "ATTR_"..name, AttributeName = name, DisplayName = name, Class = "Instance", ValueType = valType, Category = "Attributes", Tags = {}}
						props[propCount] = attrProp
						propCount = propCount + 1
						attrCount = attrCount + 1
						foundAttrs[name] = {typ,attrProp}
						if attrCount == maxAttrs then break end
					elseif foundAttrs[name][1] ~= typ then
						foundAttrs[name][2].MultiType = true
						foundAttrs[name][2].Tags.ReadOnly = true
						foundAttrs[name][2].ValueType = {Name = "string"}
					end
				end
			end
		end

		table.sort(props,function(a,b)
			if a.Category ~= b.Category then
				return (categoryOrder[a.Category] or 9999) < (categoryOrder[b.Category] or 9999)
			else
				local aOrder = (RMDCustomOrders[a.Class] and RMDCustomOrders[a.Class][a.Name]) or 9999999
				local bOrder = (RMDCustomOrders[b.Class] and RMDCustomOrders[b.Class][b.Name]) or 9999999
				if aOrder ~= bOrder then
					return aOrder < bOrder
				else
					return lower(a.Name) < lower(b.Name)
				end
			end
		end)

		-- Find conflicts and get auto-update instances
		Properties.ClassLists = classLists
		Properties.ComputeConflicts()
		--warn("CONFLICT",tick()-start)
		if #props > 0 then
			props[#props+1] = Properties.AddAttributeProp
		end

		Properties.Update()
		Properties.Refresh()
	end

	Properties.UpdateView = function()
		local maxEntries = math.ceil(propsFrame.AbsoluteSize.Y / 23)
		local maxX = propsFrame.AbsoluteSize.X
		local totalWidth = Properties.ViewWidth + Properties.MinInputWidth

		scrollV.VisibleSpace = maxEntries
		scrollV.TotalSpace = #viewList + 1
		scrollH.VisibleSpace = maxX
		scrollH.TotalSpace = totalWidth

		scrollV.Gui.Visible = #viewList + 1 > maxEntries
		scrollH.Gui.Visible = Settings.Properties.ScaleType == 0 and totalWidth > maxX

		local oldSize = propsFrame.Size
		propsFrame.Size = UDim2.new(1,(scrollV.Gui.Visible and -16 or 0),1,(scrollH.Gui.Visible and -39 or -23))
		if oldSize ~= propsFrame.Size then
			Properties.UpdateView()
		else
			scrollV:Update()
			scrollH:Update()

			if scrollV.Gui.Visible and scrollH.Gui.Visible then
				scrollV.Gui.Size = UDim2.new(0,16,1,-39)
				scrollH.Gui.Size = UDim2.new(1,-16,0,16)
				Properties.Window.GuiElems.Content.ScrollCorner.Visible = true
			else
				scrollV.Gui.Size = UDim2.new(0,16,1,-23)
				scrollH.Gui.Size = UDim2.new(1,0,0,16)
				Properties.Window.GuiElems.Content.ScrollCorner.Visible = false
			end

			Properties.Index = scrollV.Index
		end
	end

	Properties.MakeSubProp = function(prop,subName,valueType,displayName)
		local subProp = {}
		for i,v in pairs(prop) do
			subProp[i] = v
		end
		subProp.RootType = subProp.RootType or subProp.ValueType
		subProp.ValueType = valueType
		subProp.SubName = subProp.SubName and (subProp.SubName..subName) or subName
		subProp.DisplayName = displayName

		return subProp
	end

	Properties.GetExpandedProps = function(prop) -- TODO: Optimize using table
		local result = {}
		local typeData = prop.ValueType
		local typeName = typeData.Name
		local makeSubProp = Properties.MakeSubProp

		if typeName == "Vector2" then
			result[1] = makeSubProp(prop,".X",{Name = "float"})
			result[2] = makeSubProp(prop,".Y",{Name = "float"})
		elseif typeName == "Vector3" then
			result[1] = makeSubProp(prop,".X",{Name = "float"})
			result[2] = makeSubProp(prop,".Y",{Name = "float"})
			result[3] = makeSubProp(prop,".Z",{Name = "float"})
		elseif typeName == "CFrame" then
			result[1] = makeSubProp(prop,".Position",{Name = "Vector3"})
			result[2] = makeSubProp(prop,".RightVector",{Name = "Vector3"})
			result[3] = makeSubProp(prop,".UpVector",{Name = "Vector3"})
			result[4] = makeSubProp(prop,".LookVector",{Name = "Vector3"})
		elseif typeName == "UDim" then
			result[1] = makeSubProp(prop,".Scale",{Name = "float"})
			result[2] = makeSubProp(prop,".Offset",{Name = "int"})
		elseif typeName == "UDim2" then
			result[1] = makeSubProp(prop,".X",{Name = "UDim"})
			result[2] = makeSubProp(prop,".Y",{Name = "UDim"})
		elseif typeName == "Rect" then
			result[1] = makeSubProp(prop,".Min.X",{Name = "float"},"X0")
			result[2] = makeSubProp(prop,".Min.Y",{Name = "float"},"Y0")
			result[3] = makeSubProp(prop,".Max.X",{Name = "float"},"X1")
			result[4] = makeSubProp(prop,".Max.Y",{Name = "float"},"Y1")
		elseif typeName == "PhysicalProperties" then
			result[1] = makeSubProp(prop,".Density",{Name = "float"})
			result[2] = makeSubProp(prop,".Elasticity",{Name = "float"})
			result[3] = makeSubProp(prop,".ElasticityWeight",{Name = "float"})
			result[4] = makeSubProp(prop,".Friction",{Name = "float"})
			result[5] = makeSubProp(prop,".FrictionWeight",{Name = "float"})
		elseif typeName == "Ray" then
			result[1] = makeSubProp(prop,".Origin",{Name = "Vector3"})
			result[2] = makeSubProp(prop,".Direction",{Name = "Vector3"})
		elseif typeName == "NumberRange" then
			result[1] = makeSubProp(prop,".Min",{Name = "float"})
			result[2] = makeSubProp(prop,".Max",{Name = "float"})
		elseif typeName == "Faces" then
			result[1] = makeSubProp(prop,".Back",{Name = "bool"})
			result[2] = makeSubProp(prop,".Bottom",{Name = "bool"})
			result[3] = makeSubProp(prop,".Front",{Name = "bool"})
			result[4] = makeSubProp(prop,".Left",{Name = "bool"})
			result[5] = makeSubProp(prop,".Right",{Name = "bool"})
			result[6] = makeSubProp(prop,".Top",{Name = "bool"})
		elseif typeName == "Axes" then
			result[1] = makeSubProp(prop,".X",{Name = "bool"})
			result[2] = makeSubProp(prop,".Y",{Name = "bool"})
			result[3] = makeSubProp(prop,".Z",{Name = "bool"})
		end

		if prop.Name == "SoundId" and prop.Class == "Sound" then
			result[1] = Properties.SoundPreviewProp
		end

		return result
	end

	Properties.Update = function()
		table.clear(viewList)

		local nameWidthCache = Properties.NameWidthCache
		local lastCategory
		local count = 1
		local maxWidth,maxDepth = 0,1

		local textServ = service.TextService
		local getTextSize = textServ.GetTextSize
		local font = Enum.Font.SourceSans
		local size = Vector2.new(math.huge,20)
		local stringSplit = string.split
		local entryIndent = Properties.EntryIndent
		local isFirstScaleType = Settings.Properties.ScaleType == 0
		local find,lower = string.find,string.lower
		local searchText = (#Properties.SearchText > 0 and lower(Properties.SearchText))

		local function recur(props,depth)
			for i = 1,#props do
				local prop = props[i]
				local propName = prop.Name
				local subName = prop.SubName
				local category = prop.Category

				local visible
				if searchText and depth == 1 then
					if find(lower(propName),searchText,1,true) or (not prop.IsAttribute and find(lower(Main.DisplayPropertyName(propName)),searchText,1,true)) then
						visible = true
					end
				else
					visible = true
				end

				if visible and lastCategory ~= category then
					viewList[count] = {CategoryName = category}
					count = count + 1
					lastCategory = category
				end

				if (expanded["CAT_"..category] and visible) or prop.SpecialRow then
					if depth > 1 then prop.Depth = depth if depth > maxDepth then maxDepth = depth end end

					if isFirstScaleType then
						local nameArr = subName and stringSplit(subName,".")
						local displayName = prop.DisplayName or (nameArr and nameArr[#nameArr]) or propName

						if not prop.IsAttribute then displayName = Main.DisplayPropertyName(displayName) end
						local nameWidth = nameWidthCache[displayName]
						if not nameWidth then nameWidth = getTextSize(textServ,displayName,14,font,size).X nameWidthCache[displayName] = nameWidth end

						local totalWidth = nameWidth + entryIndent*depth
						if totalWidth > maxWidth then
							maxWidth = totalWidth
						end
					end

					viewList[count] = prop
					count = count + 1

					local fullName = prop.Class.."."..prop.Name..(prop.SubName or "")
					if expanded[fullName] then
						local nextDepth = depth+1
						local expandedProps = Properties.GetExpandedProps(prop)
						if #expandedProps > 0 then
							recur(expandedProps,nextDepth)
						end
					end
				end
			end
		end
		recur(props,1)

		inputProp = nil
		Properties.ViewWidth = maxWidth + 9 + Properties.EntryOffset
		Properties.UpdateView()
	end

	Properties.NewPropEntry = function(index)
		local newEntry = Properties.EntryTemplate:Clone()
		local nameFrame = newEntry.NameFrame
		local valueFrame = newEntry.ValueFrame
		local newCheckbox = Lib.Checkbox.new(1)
		newCheckbox.Gui.Position = UDim2.new(0,3,0,3)
		newCheckbox.Gui.Parent = valueFrame
		newCheckbox.OnInput:Connect(function()
			local prop = viewList[index + Properties.Index]
			if not prop then return end

			if prop.ValueType.Name == "PhysicalProperties" then
				Properties.SetProp(prop,newCheckbox.Toggled and true or nil)
			else
				Properties.SetProp(prop,newCheckbox.Toggled)
			end
		end)
		checkboxes[index] = newCheckbox

		local iconFrame = Main.MiscIcons:GetLabel()
		iconFrame.Position = UDim2.new(0,2,0,3)
		iconFrame.Parent = newEntry.ValueFrame.RightButton

		newEntry.Position = UDim2.new(0,0,0,23*(index-1))

		nameFrame.Expand.InputBegan:Connect(function(input)
			local prop = viewList[index + Properties.Index]
			if not prop or input.UserInputType ~= Enum.UserInputType.MouseMovement then return end

			local fullName = (prop.CategoryName and "CAT_"..prop.CategoryName) or prop.Class.."."..prop.Name..(prop.SubName or "")

			Main.MiscIcons:DisplayByKey(newEntry.NameFrame.Expand.Icon, expanded[fullName] and "Collapse_Over" or "Expand_Over")
		end)

		nameFrame.Expand.InputEnded:Connect(function(input)
			local prop = viewList[index + Properties.Index]
			if not prop or input.UserInputType ~= Enum.UserInputType.MouseMovement then return end

			local fullName = (prop.CategoryName and "CAT_"..prop.CategoryName) or prop.Class.."."..prop.Name..(prop.SubName or "")

			Main.MiscIcons:DisplayByKey(newEntry.NameFrame.Expand.Icon, expanded[fullName] and "Collapse" or "Expand")
		end)

		nameFrame.Expand.MouseButton1Down:Connect(function()
			local prop = viewList[index + Properties.Index]
			if not prop then return end

			local fullName = (prop.CategoryName and "CAT_"..prop.CategoryName) or prop.Class.."."..prop.Name..(prop.SubName or "")
			if not prop.CategoryName and not Properties.ExpandableTypes[prop.ValueType and prop.ValueType.Name] and not Properties.ExpandableProps[fullName] then return end

			expanded[fullName] = not expanded[fullName]
			Properties.Update()
			Properties.Refresh()
		end)

		nameFrame.PropName.InputBegan:Connect(function(input)
			local prop = viewList[index + Properties.Index]
			if not prop then return end
			if input.UserInputType == Enum.UserInputType.MouseMovement and not nameFrame.PropName.TextFits then
				local fullNameFrame = Properties.FullNameFrame	
				local nameArr = string.split(prop.Class.."."..prop.Name..(prop.SubName or ""),".")
				local dispName = prop.DisplayName or nameArr[#nameArr]
				local sizeX = service.TextService:GetTextSize(dispName,14,Enum.Font.SourceSans,Vector2.new(math.huge,20)).X

				fullNameFrame.TextLabel.Text = dispName
				--fullNameFrame.Position = UDim2.new(0,Properties.EntryIndent*(prop.Depth or 1) + Properties.EntryOffset,0,23*(index-1))
				fullNameFrame.Size = UDim2.new(0,sizeX + 4,0,22)
				fullNameFrame.Visible = true
				Properties.FullNameFrameIndex = index
				Properties.FullNameFrameAttach.SetData(fullNameFrame, {Target = nameFrame})
				Properties.FullNameFrameAttach.Enable()
			end
		end)

		nameFrame.PropName.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement and Properties.FullNameFrameIndex == index then
				Properties.FullNameFrame.Visible = false
				Properties.FullNameFrameAttach.Disable()
			end
		end)

		valueFrame.ValueBox.MouseButton1Down:Connect(function()
			local prop = viewList[index + Properties.Index]
			if not prop then return end

			Properties.SetInputProp(prop,index)
		end)

		valueFrame.ColorButton.MouseButton1Down:Connect(function()
			local prop = viewList[index + Properties.Index]
			if not prop then return end

			Properties.SetInputProp(prop,index,"color")
		end)

		valueFrame.RightButton.MouseButton1Click:Connect(function()
			local prop = viewList[index + Properties.Index]
			if not prop then return end

			local fullName = prop.Class.."."..prop.Name..(prop.SubName or "")
			local inputFullName = inputProp and (inputProp.Class.."."..inputProp.Name..(inputProp.SubName or ""))

			if fullName == inputFullName and inputProp.ValueType.Category == "Class" then
				inputProp = nil
				Properties.SetProp(prop,nil)
			else
				Properties.SetInputProp(prop,index,"right")
			end
		end)

		nameFrame.ToggleAttributes.MouseButton1Click:Connect(function()
			Settings.Properties.ShowAttributes = not Settings.Properties.ShowAttributes
			Properties.ShowExplorerProps()
		end)

		newEntry.RowButton.MouseButton1Click:Connect(function()
			Properties.DisplayAddAttributeWindow()
		end)

		newEntry.EditAttributeButton.MouseButton1Down:Connect(function()
			local prop = viewList[index + Properties.Index]
			if not prop then return end

			Properties.DisplayAttributeContext(prop)
		end)

		valueFrame.SoundPreview.ControlButton.MouseButton1Click:Connect(function()
			if Properties.PreviewSound and Properties.PreviewSound.Playing then
				Properties.SetSoundPreview(false)
			else
				local soundObj = Properties.FindFirstObjWhichIsA("Sound")
				if soundObj then Properties.SetSoundPreview(soundObj) end
			end
		end)

		valueFrame.SoundPreview.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end

			local releaseEvent,mouseEvent
			releaseEvent = service.UserInputService.InputEnded:Connect(function(input)
				if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
				releaseEvent:Disconnect()
				mouseEvent:Disconnect()
			end)

			local timeLine = newEntry.ValueFrame.SoundPreview.TimeLine
			local soundObj = Properties.FindFirstObjWhichIsA("Sound")
			if soundObj then Properties.SetSoundPreview(soundObj,true) end

			local function update(input)
				local sound = Properties.PreviewSound
				if not sound or sound.TimeLength == 0 then return end

				local mouseX = input.Position.X
				local timeLineSize = timeLine.AbsoluteSize
				local relaX = mouseX - timeLine.AbsolutePosition.X

				if timeLineSize.X <= 1 then return end
				if relaX < 0 then relaX = 0 elseif relaX >= timeLineSize.X then relaX = timeLineSize.X-1 end

				local perc = (relaX/(timeLineSize.X-1))
				sound.TimePosition = perc*sound.TimeLength
				timeLine.Slider.Position = UDim2.new(perc,-4,0,-8)
			end
			update(input)

			mouseEvent = service.UserInputService.InputChanged:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement then
					update(input)
				end
			end)
		end)

		newEntry.Parent = propsFrame

		return {
			Gui = newEntry,
			GuiElems = {
				NameFrame = nameFrame,
				ValueFrame = valueFrame,
				PropName = nameFrame.PropName,
				ValueBox = valueFrame.ValueBox,
				Expand = nameFrame.Expand,
				ColorButton = valueFrame.ColorButton,
				ColorPreview = valueFrame.ColorButton.ColorPreview,
				Gradient = valueFrame.ColorButton.ColorPreview.UIGradient,
				EnumArrow = valueFrame.EnumArrow,
				Checkbox = valueFrame.Checkbox,
				RightButton = valueFrame.RightButton,
				RightButtonIcon = iconFrame,
				RowButton = newEntry.RowButton,
				EditAttributeButton = newEntry.EditAttributeButton,
				ToggleAttributes = nameFrame.ToggleAttributes,
				SoundPreview = valueFrame.SoundPreview,
				SoundPreviewSlider = valueFrame.SoundPreview.TimeLine.Slider
			}
		}
	end

	Properties.GetSoundPreviewEntry = function()
		for i = 1,#viewList do
			if viewList[i] == Properties.SoundPreviewProp then
				return propEntries[i - Properties.Index]
			end
		end
	end

	Properties.SetSoundPreview = function(soundObj,noplay)
		local sound = Properties.PreviewSound
		if not sound then
			sound = Instance.new("Sound")
			sound.Name = "Preview"
			sound.Paused:Connect(function()
				local entry = Properties.GetSoundPreviewEntry()
				if entry then Main.MiscIcons:DisplayByKey(entry.GuiElems.SoundPreview.ControlButton.Icon, "Play") end
			end)
			sound.Resumed:Connect(function() Properties.Refresh() end)
			sound.Ended:Connect(function()
				local entry = Properties.GetSoundPreviewEntry()
				if entry then entry.GuiElems.SoundPreviewSlider.Position = UDim2.new(0,-4,0,-8) end
				Properties.Refresh()
			end)
			sound.Parent = window.Gui
			Properties.PreviewSound = sound
		end

		if not soundObj then
			sound:Pause()
		else
			local newId = sound.SoundId ~= soundObj.SoundId
			sound.SoundId = soundObj.SoundId
			sound.PlaybackSpeed = soundObj.PlaybackSpeed
			sound.Volume = soundObj.Volume
			if newId then sound.TimePosition = 0 end
			if not noplay then sound:Resume() end

			coroutine.wrap(function()
				local previewTime = tick()
				Properties.SoundPreviewTime = previewTime
				while previewTime == Properties.SoundPreviewTime and sound.Playing do
					local entry = Properties.GetSoundPreviewEntry()
					if entry then
						local tl = sound.TimeLength
						local perc = sound.TimePosition/(tl == 0 and 1 or tl)
						entry.GuiElems.SoundPreviewSlider.Position = UDim2.new(perc,-4,0,-8)
					end
					Lib.FastWait()
				end
			end)()
			Properties.Refresh()
		end
	end

	Properties.DisplayAttributeContext = function(prop)
		local context = Properties.AttributeContext
		if not context then
			context = Lib.ContextMenu.new()
			context.Iconless = true
			context.Width = 80
		end
		context:Clear()

		context:Add({Name = "Edit", Localize = true, OnClick = function()
			Properties.DisplayAddAttributeWindow(prop)
		end})
		context:Add({Name = "Delete", Localize = true, OnClick = function()
			Properties.SetProp(prop,nil,true)
			Properties.ShowExplorerProps()
		end})

		context:Show()
	end

	Properties.DisplayAddAttributeWindow = function(editAttr)
		local win = Properties.AddAttributeWindow
		if not win then
			win = Lib.Window.new()
			win.Alignable = false
			win.Resizable = false
			win:SetTitle("Add Attribute")
			win:SetSize(200,130)

			local saveButton = Lib.Button.new()
			local nameLabel = Lib.Label.new()
			Main.BindUIText(nameLabel,"Name")
			nameLabel.Position = UDim2.new(0,30,0,10)
			nameLabel.Size = UDim2.new(0,40,0,20)
			win:Add(nameLabel)

			local nameBox = Lib.ViewportTextBox.new()
			nameBox.Position = UDim2.new(0,75,0,10)
			nameBox.Size = UDim2.new(0,120,0,20)
			win:Add(nameBox,"NameBox")
			nameBox.TextBox:GetPropertyChangedSignal("Text"):Connect(function()
				saveButton:SetDisabled(#nameBox:GetText() == 0)
			end)

			local typeLabel = Lib.Label.new()
			Main.BindUIText(typeLabel,"Type")
			typeLabel.Position = UDim2.new(0,30,0,40)
			typeLabel.Size = UDim2.new(0,40,0,20)
			win:Add(typeLabel)

			local typeChooser = Lib.DropDown.new()
			typeChooser.CanBeEmpty = false
			typeChooser.Position = UDim2.new(0,75,0,40)
			typeChooser.Size = UDim2.new(0,120,0,20)
			typeChooser:SetOptions(Properties.AllowedAttributeTypes)
			win:Add(typeChooser,"TypeChooser")

			local errorLabel = Lib.Label.new()
			errorLabel.Text = ""
			errorLabel.Position = UDim2.new(0,5,1,-45)
			errorLabel.Size = UDim2.new(1,-10,0,20)
			errorLabel.TextColor3 = Settings.Theme.Important
			win.ErrorLabel = errorLabel
			win:Add(errorLabel,"Error")

			local cancelButton = Lib.Button.new()
			Main.BindUIText(cancelButton,"Cancel")
			cancelButton.Position = UDim2.new(1,-97,1,-25)
			cancelButton.Size = UDim2.new(0,92,0,20)
			cancelButton.OnClick:Connect(function()
				win:Close()
			end)
			win:Add(cancelButton)

			Main.BindUIText(saveButton,"Save")
			saveButton.Position = UDim2.new(0,5,1,-25)
			saveButton.Size = UDim2.new(0,92,0,20)
			saveButton.OnClick:Connect(function()
				local name = nameBox:GetText()
				if #name > 100 then
					errorLabel.Text = "Error: Name over 100 chars"
					return
				elseif name:sub(1,3) == "RBX" then
					errorLabel.Text = "Error: Name begins with 'RBX'"
					return
				end

				local typ = typeChooser.Selected
				local valType = {Name = Properties.TypeNameConvert[typ] or typ, Category = "DataType"}
				local attrProp = {IsAttribute = true, Name = "ATTR_"..name, AttributeName = name, DisplayName = name, Class = "Instance", ValueType = valType, Category = "Attributes", Tags = {}}

				Settings.Properties.ShowAttributes = true
				Properties.SetProp(attrProp,Properties.DefaultPropValue[valType.Name],true,Properties.EditingAttribute)
				Properties.ShowExplorerProps()
				win:Close()
			end)
			win:Add(saveButton,"SaveButton")

			Properties.AddAttributeWindow = win
		end

		Properties.EditingAttribute = editAttr
		win:SetTitle(editAttr and "Edit Attribute "..editAttr.AttributeName or "Add Attribute")
		win.Elements.Error.Text = ""
		win.Elements.NameBox:SetText("")
		win.Elements.SaveButton:SetDisabled(true)
		win.Elements.TypeChooser:SetSelected(1)
		win:Show()
	end

	Properties.IsTextEditable = function(prop)
		local typeData = prop.ValueType
		local typeName = typeData.Name

		return typeName ~= "bool" and typeData.Category ~= "Enum" and typeData.Category ~= "Class" and typeName ~= "BrickColor"
	end

	Properties.DisplayEnumDropdown = function(entryIndex)
		local context = Properties.EnumContext
		if not context then
			context = Lib.ContextMenu.new()
			context.Iconless = true
			context.MaxHeight = 200
			context.ReverseYOffset = 22
			Properties.EnumDropdown = context
		end

		if not inputProp or inputProp.ValueType.Category ~= "Enum" then return end
		local prop = inputProp

		local entry = propEntries[entryIndex]
		local valueFrame = entry.GuiElems.ValueFrame

		local enum = Enum[prop.ValueType.Name]
		if not enum then return end

		local sorted = {}
		for name,enum in next,enum:GetEnumItems() do
			sorted[#sorted+1] = enum
		end
		table.sort(sorted,function(a,b) return a.Name < b.Name end)

		context:Clear()

		local function onClick(name)
			if prop ~= inputProp then return end

			local enumItem = enum[name]
			inputProp = nil
			Properties.SetProp(prop,enumItem)
		end

		for i = 1,#sorted do
			local enumItem = sorted[i]
			context:Add({Name = enumItem.Name, OnClick = onClick})
		end

		context.Width = valueFrame.AbsoluteSize.X
		context:Show(valueFrame.AbsolutePosition.X, valueFrame.AbsolutePosition.Y + 22)
	end

	Properties.DisplayBrickColorEditor = function(prop,entryIndex,col)
		local editor = Properties.BrickColorEditor
		if not editor then
			editor = Lib.BrickColorPicker.new()
			editor.Gui.DisplayOrder = Main.DisplayOrders.Menu
			editor.ReverseYOffset = 22

			editor.OnSelect:Connect(function(col)
				if not editor.CurrentProp or editor.CurrentProp.ValueType.Name ~= "BrickColor" then return end

				if editor.CurrentProp == inputProp then inputProp = nil end
				Properties.SetProp(editor.CurrentProp,BrickColor.new(col))
			end)

			editor.OnMoreColors:Connect(function() -- TODO: Special Case BasePart.BrickColor to BasePart.Color
				editor:Close()
				local colProp
				for i,v in pairs(API.Classes.BasePart.Properties) do
					if v.Name == "Color" then
						colProp = v
						break
					end
				end
				Properties.DisplayColorEditor(colProp,editor.SavedColor.Color)
			end)

			Properties.BrickColorEditor = editor
		end

		local entry = propEntries[entryIndex]
		local valueFrame = entry.GuiElems.ValueFrame

		editor.CurrentProp = prop
		editor.SavedColor = col
		if prop and prop.Class == "BasePart" and prop.Name == "BrickColor" then
			editor:SetMoreColorsVisible(true)
		else
			editor:SetMoreColorsVisible(false)
		end
		editor:Show(valueFrame.AbsolutePosition.X, valueFrame.AbsolutePosition.Y + 22)
	end

	Properties.DisplayColorEditor = function(prop,col)
		local editor = Properties.ColorEditor
		if not editor then
			editor = Lib.ColorPicker.new()

			editor.OnSelect:Connect(function(col)
				if not editor.CurrentProp then return end
				local typeName = editor.CurrentProp.ValueType.Name
				if typeName ~= "Color3" and typeName ~= "BrickColor" then return end

				local colVal = (typeName == "Color3" and col or BrickColor.new(col))

				if editor.CurrentProp == inputProp then inputProp = nil end
				Properties.SetProp(editor.CurrentProp,colVal)
			end)

			Properties.ColorEditor = editor
		end

		editor.CurrentProp = prop
		if col then
			editor:SetColor(col)
		else
			local firstVal = Properties.GetFirstPropVal(prop)
			if firstVal then editor:SetColor(firstVal) end
		end
		editor:Show()
	end

	Properties.DisplayNumberSequenceEditor = function(prop,seq)
		local editor = Properties.NumberSequenceEditor
		if not editor then
			editor = Lib.NumberSequenceEditor.new()

			editor.OnSelect:Connect(function(val)
				if not editor.CurrentProp or editor.CurrentProp.ValueType.Name ~= "NumberSequence" then return end

				if editor.CurrentProp == inputProp then inputProp = nil end
				Properties.SetProp(editor.CurrentProp,val)
			end)

			Properties.NumberSequenceEditor = editor
		end

		editor.CurrentProp = prop
		if seq then
			editor:SetSequence(seq)
		else
			local firstVal = Properties.GetFirstPropVal(prop)
			if firstVal then editor:SetSequence(firstVal) end
		end
		editor:Show()
	end

	Properties.DisplayColorSequenceEditor = function(prop,seq)
		local editor = Properties.ColorSequenceEditor
		if not editor then
			editor = Lib.ColorSequenceEditor.new()

			editor.OnSelect:Connect(function(val)
				if not editor.CurrentProp or editor.CurrentProp.ValueType.Name ~= "ColorSequence" then return end

				if editor.CurrentProp == inputProp then inputProp = nil end
				Properties.SetProp(editor.CurrentProp,val)
			end)

			Properties.ColorSequenceEditor = editor
		end

		editor.CurrentProp = prop
		if seq then
			editor:SetSequence(seq)
		else
			local firstVal = Properties.GetFirstPropVal(prop)
			if firstVal then editor:SetSequence(firstVal) end
		end
		editor:Show()
	end

	Properties.GetFirstPropVal = function(prop)
		local first = Properties.FindFirstObjWhichIsA(prop.Class)
		if first then
			return Properties.GetPropVal(prop,first)
		end
	end

	Properties.GetPropVal = function(prop,obj)
		if prop.MultiType then return "<Multiple Types>" end
		if not obj then return end

		local propVal
		if prop.IsAttribute then
			propVal = getAttribute(obj,prop.AttributeName)
			if propVal == nil then return nil end

			local typ = typeof(propVal)
			local currentType = Properties.TypeNameConvert[typ] or typ
			if prop.RootType then
				if prop.RootType.Name ~= currentType then
					return nil
				end
			elseif prop.ValueType.Name ~= currentType then
				return nil
			end
		else
			propVal = obj[prop.Name]
		end
		if prop.SubName then
			local indexes = string.split(prop.SubName,".")
			for i = 1,#indexes do
				local indexName = indexes[i]
				if #indexName > 0 and propVal then
					propVal = propVal[indexName]
				end
			end
		end

		return propVal
	end

	Properties.SelectObject = function(obj)
		if inputProp and inputProp.ValueType.Category == "Class" then
			local prop = inputProp
			inputProp = nil

			if isa(obj,prop.ValueType.Name) then
				Properties.SetProp(prop,obj)
			else
				Properties.Refresh()
			end

			return true
		end

		return false
	end

	Properties.DisplayProp = function(prop,entryIndex)
		local propName = prop.Name
		local typeData = prop.ValueType
		local typeName = typeData.Name
		local tags = prop.Tags
		local gName = prop.Class.."."..prop.Name..(prop.SubName or "")
		local propObj = autoUpdateObjs[gName]
		local entryData = propEntries[entryIndex]
		local UDim2 = UDim2

		local guiElems = entryData.GuiElems
		local valueFrame = guiElems.ValueFrame
		local valueBox = guiElems.ValueBox
		local colorButton = guiElems.ColorButton
		local colorPreview = guiElems.ColorPreview
		local gradient = guiElems.Gradient
		local enumArrow = guiElems.EnumArrow
		local checkbox = guiElems.Checkbox
		local rightButton = guiElems.RightButton
		local soundPreview = guiElems.SoundPreview

		local propVal = Properties.GetPropVal(prop,propObj)
		local inputFullName = inputProp and (inputProp.Class.."."..inputProp.Name..(inputProp.SubName or ""))

		local offset = 4
		local endOffset = 6

		-- Offsetting the ValueBox for ValueType specific buttons
		if (typeName == "Color3" or typeName == "BrickColor" or typeName == "ColorSequence") then
			colorButton.Visible = true
			enumArrow.Visible = false
			if propVal then
				gradient.Color = (typeName == "Color3" and ColorSequence.new(propVal)) or (typeName == "BrickColor" and ColorSequence.new(propVal.Color)) or propVal
			else
				gradient.Color = ColorSequence.new(Color3.new(1,1,1))
			end
			colorPreview.BorderColor3 = (typeName == "ColorSequence" and Color3.new(1,1,1) or Color3.new(0,0,0))
			offset = 22
			endOffset = 24 + (typeName == "ColorSequence" and 20 or 0)
		elseif typeData.Category == "Enum" then
			colorButton.Visible = false
			enumArrow.Visible = not prop.Tags.ReadOnly
			endOffset = 22
		elseif (gName == inputFullName and typeData.Category == "Class") or typeName == "NumberSequence" then
			colorButton.Visible = false
			enumArrow.Visible = false
			endOffset = 26
		else
			colorButton.Visible = false
			enumArrow.Visible = false
		end

		valueBox.Position = UDim2.new(0,offset,0,0)
		valueBox.Size = UDim2.new(1,-endOffset,1,0)

		-- Right button
		if inputFullName == gName and typeData.Category == "Class" then
			Main.MiscIcons:DisplayByKey(guiElems.RightButtonIcon, "Delete")
			guiElems.RightButtonIcon.Visible = true
			rightButton.Text = ""
			rightButton.Visible = true
		elseif typeName == "NumberSequence" or typeName == "ColorSequence" then
			guiElems.RightButtonIcon.Visible = false
			rightButton.Text = "..."
			rightButton.Visible = true
		else
			rightButton.Visible = false
		end

		-- Displays the correct ValueBox for the ValueType, and sets it to the prop value
		if typeName == "bool" or typeName == "PhysicalProperties" then
			valueBox.Visible = false
			checkbox.Visible = true
			soundPreview.Visible = false
			checkboxes[entryIndex].Disabled = tags.ReadOnly
			if typeName == "PhysicalProperties" and autoUpdateObjs[gName] then
				checkboxes[entryIndex]:SetState(propVal and true or false)
			else
				checkboxes[entryIndex]:SetState(propVal)
			end
		elseif typeName == "SoundPlayer" then
			valueBox.Visible = false
			checkbox.Visible = false
			soundPreview.Visible = true
			local playing = Properties.PreviewSound and Properties.PreviewSound.Playing
			Main.MiscIcons:DisplayByKey(soundPreview.ControlButton.Icon, playing and "Pause" or "Play")
		else
			valueBox.Visible = true
			checkbox.Visible = false
			soundPreview.Visible = false

			if propVal ~= nil then
				if typeName == "Color3" then
					valueBox.Text = "["..Lib.ColorToBytes(propVal).."]"
				elseif typeData.Category == "Enum" then
					valueBox.Text = propVal.Name
				elseif Properties.RoundableTypes[typeName] and Settings.Properties.NumberRounding then
					local rawStr = Properties.ValueToString(prop,propVal)
					valueBox.Text = rawStr:gsub("-?%d+%.%d+",function(num)
						return tostring(tonumber(("%."..Settings.Properties.NumberRounding.."f"):format(num)))
					end)
				else
					valueBox.Text = Properties.ValueToString(prop,propVal)
				end
			else
				valueBox.Text = ""
			end

			valueBox.TextColor3 = tags.ReadOnly and Settings.Theme.PlaceholderText or Settings.Theme.Text
		end
	end

	Properties.Refresh = function()
		local maxEntries = math.max(math.ceil((propsFrame.AbsoluteSize.Y) / 23),0)	
		local maxX = propsFrame.AbsoluteSize.X
		local valueWidth = math.max(Properties.MinInputWidth,maxX-Properties.ViewWidth)
		local inputPropVisible = false
		local isa = game.IsA
		local UDim2 = UDim2
		local stringSplit = string.split
		local scaleType = Settings.Properties.ScaleType

		-- Clear connections
		for i = 1,#propCons do
			propCons[i]:Disconnect()
		end
		table.clear(propCons)

		-- Hide full name viewer
		Properties.FullNameFrame.Visible = false
		Properties.FullNameFrameAttach.Disable()

		for i = 1,maxEntries do
			local entryData = propEntries[i]
			if not propEntries[i] then entryData = Properties.NewPropEntry(i) propEntries[i] = entryData end

			local entry = entryData.Gui
			local guiElems = entryData.GuiElems
			local nameFrame = guiElems.NameFrame
			local propNameLabel = guiElems.PropName
			local valueFrame = guiElems.ValueFrame
			local expand = guiElems.Expand
			local valueBox = guiElems.ValueBox
			local propNameBox = guiElems.PropName
			local rightButton = guiElems.RightButton
			local editAttributeButton = guiElems.EditAttributeButton
			local toggleAttributes = guiElems.ToggleAttributes

			local prop = viewList[i + Properties.Index]
			if prop then
				local entryXOffset = (scaleType == 0 and scrollH.Index or 0)
				entry.Visible = true
				entry.Position = UDim2.new(0,-entryXOffset,0,entry.Position.Y.Offset)
				entry.Size = UDim2.new(scaleType == 0 and 0 or 1, scaleType == 0 and Properties.ViewWidth + valueWidth or 0,0,22)

				if prop.SpecialRow then
					if prop.SpecialRow == "AddAttribute" then
						nameFrame.Visible = false
						valueFrame.Visible = false
						guiElems.RowButton.Visible = true
						guiElems.RowButton.Text = Main.UIText("Add Attribute")
					end
				else
					-- Revert special row stuff
					nameFrame.Visible = true
					guiElems.RowButton.Visible = false

					local depth = Properties.EntryIndent*(prop.Depth or 1)
					local leftOffset = depth + Properties.EntryOffset
					nameFrame.Position = UDim2.new(0,leftOffset,0,0)
					propNameLabel.Size = UDim2.new(1,-2 - (scaleType == 0 and 0 or 6),1,0)

					local gName = (prop.CategoryName and "CAT_"..prop.CategoryName) or prop.Class.."."..prop.Name..(prop.SubName or "")

					if prop.CategoryName then
						entry.BackgroundColor3 = Settings.Theme.Main1
						valueFrame.Visible = false

						propNameBox.Text = Main.DisplayPropertyName(prop.CategoryName)
						propNameBox.Font = Enum.Font.SourceSansBold
						expand.Visible = true
						propNameBox.TextColor3 = Settings.Theme.Text
						nameFrame.BackgroundTransparency = 1
						nameFrame.Size = UDim2.new(1,0,1,0)
						editAttributeButton.Visible = false

						local showingAttrs = Settings.Properties.ShowAttributes
						toggleAttributes.Position = UDim2.new(1,-85-leftOffset,0,0)
						toggleAttributes.Text = Main.UIText(showingAttrs and "[Setting: ON]" or "[Setting: OFF]")
						toggleAttributes.TextColor3 = Settings.Theme.Text
						toggleAttributes.Visible = (prop.CategoryName == "Attributes")
					else
						local propName = prop.Name
						local typeData = prop.ValueType
						local typeName = typeData.Name
						local tags = prop.Tags
						local propObj = autoUpdateObjs[gName]

						local attributeOffset = (prop.IsAttribute and 20 or 0)
						editAttributeButton.Visible = (prop.IsAttribute and not prop.RootType)
						toggleAttributes.Visible = false

						-- Moving around the frames
						if scaleType == 0 then
							nameFrame.Size = UDim2.new(0,Properties.ViewWidth - leftOffset - 1,1,0)
							valueFrame.Position = UDim2.new(0,Properties.ViewWidth,0,0)
							valueFrame.Size = UDim2.new(0,valueWidth - attributeOffset,1,0)
						else
							nameFrame.Size = UDim2.new(0.5,-leftOffset - 1,1,0)
							valueFrame.Position = UDim2.new(0.5,0,0,0)
							valueFrame.Size = UDim2.new(0.5,-attributeOffset,1,0)
						end

						local nameArr = stringSplit(gName,".")
						propNameBox.Text = prop.IsAttribute and (prop.DisplayName or nameArr[#nameArr]) or Main.DisplayPropertyName(prop.DisplayName or nameArr[#nameArr])
						propNameBox.Font = Enum.Font.SourceSans
						entry.BackgroundColor3 = Settings.Theme.Main2
						valueFrame.Visible = true

						expand.Visible = typeData.Category == "DataType" and Properties.ExpandableTypes[typeName] or Properties.ExpandableProps[gName]
						propNameBox.TextColor3 = tags.ReadOnly and Settings.Theme.PlaceholderText or Settings.Theme.Text

						-- Display property value
						Properties.DisplayProp(prop,i)
						if propObj then
							if prop.IsAttribute then
								propCons[#propCons+1] = getAttributeChangedSignal(propObj,prop.AttributeName):Connect(function()
									Properties.DisplayProp(prop,i)
								end)
							else
								propCons[#propCons+1] = getPropChangedSignal(propObj,propName):Connect(function()
									Properties.DisplayProp(prop,i)
								end)
							end
						end

						-- Position and resize Input Box
						local beforeVisible = valueBox.Visible
						local inputFullName = inputProp and (inputProp.Class.."."..inputProp.Name..(inputProp.SubName or ""))
						if gName == inputFullName then
							nameFrame.BackgroundColor3 = Settings.Theme.ListSelection
							nameFrame.BackgroundTransparency = 0
							if typeData.Category == "Class" or typeData.Category == "Enum" or typeName == "BrickColor" then
								valueFrame.BackgroundColor3 = Settings.Theme.TextBox
								valueFrame.BackgroundTransparency = 0
								valueBox.Visible = true
							else
								inputPropVisible = true
								local scale = (scaleType == 0 and 0 or 0.5)
								local offset = (scaleType == 0 and Properties.ViewWidth-scrollH.Index or 0)
								local endOffset = 0

								if typeName == "Color3" or typeName == "ColorSequence" then
									offset = offset + 22
								end

								if typeName == "NumberSequence" or typeName == "ColorSequence" then
									endOffset = 20
								end

								inputBox.Position = UDim2.new(scale,offset,0,entry.Position.Y.Offset)
								inputBox.Size = UDim2.new(1-scale,-offset-endOffset-attributeOffset,0,22)
								inputBox.Visible = true
								valueBox.Visible = false
							end
						else
							nameFrame.BackgroundColor3 = Settings.Theme.Main1
							nameFrame.BackgroundTransparency = 1
							valueFrame.BackgroundColor3 = Settings.Theme.Main1
							valueFrame.BackgroundTransparency = 1
							valueBox.Visible = beforeVisible
						end
					end

					-- Expand
					if prop.CategoryName or Properties.ExpandableTypes[prop.ValueType and prop.ValueType.Name] or Properties.ExpandableProps[gName] then
						if Lib.CheckMouseInGui(expand) then
							Main.MiscIcons:DisplayByKey(expand.Icon, expanded[gName] and "Collapse_Over" or "Expand_Over")
						else
							Main.MiscIcons:DisplayByKey(expand.Icon, expanded[gName] and "Collapse" or "Expand")
						end
						expand.Visible = true
					else
						expand.Visible = false
					end
				end
				entry.Visible = true
			else
				entry.Visible = false
			end
		end

		if not inputPropVisible then
			inputBox.Visible = false
		end

		for i = maxEntries+1,#propEntries do
			propEntries[i].Gui:Destroy()
			propEntries[i] = nil
			checkboxes[i] = nil
		end
	end

	Properties.SetProp = function(prop,val,noupdate,prevAttribute)
		local sList = Explorer.Selection.List
		local propName = prop.Name
		local subName = prop.SubName
		local propClass = prop.Class
		local typeData = prop.ValueType
		local typeName = typeData.Name
		local attributeName = prop.AttributeName
		local rootTypeData = prop.RootType
		local rootTypeName = rootTypeData and rootTypeData.Name
		local fullName = prop.Class.."."..prop.Name..(prop.SubName or "")
		local Vector3 = Vector3

		for i = 1,#sList do
			local node = sList[i]
			local obj = node.Obj

			if isa(obj,propClass) then
				pcall(function()
					local setVal = val
					local root
					if prop.IsAttribute then
						root = getAttribute(obj,attributeName)
					else
						root = obj[propName]
					end

					if prevAttribute then
						if prevAttribute.ValueType.Name == typeName then
							setVal = getAttribute(obj,prevAttribute.AttributeName) or setVal
						end
						setAttribute(obj,prevAttribute.AttributeName,nil)
					end

					if rootTypeName then
						if rootTypeName == "Vector2" then
							setVal = Vector2.new((subName == ".X" and setVal) or root.X, (subName == ".Y" and setVal) or root.Y)
						elseif rootTypeName == "Vector3" then
							setVal = Vector3.new((subName == ".X" and setVal) or root.X, (subName == ".Y" and setVal) or root.Y, (subName == ".Z" and setVal) or root.Z)
						elseif rootTypeName == "UDim" then
							setVal = UDim.new((subName == ".Scale" and setVal) or root.Scale, (subName == ".Offset" and setVal) or root.Offset)
						elseif rootTypeName == "UDim2" then
							local rootX,rootY = root.X,root.Y
							local X_UDim = (subName == ".X" and setVal) or UDim.new((subName == ".X.Scale" and setVal) or rootX.Scale, (subName == ".X.Offset" and setVal) or rootX.Offset)
							local Y_UDim = (subName == ".Y" and setVal) or UDim.new((subName == ".Y.Scale" and setVal) or rootY.Scale, (subName == ".Y.Offset" and setVal) or rootY.Offset)
							setVal = UDim2.new(X_UDim,Y_UDim)
						elseif rootTypeName == "CFrame" then
							local rootPos,rootRight,rootUp,rootLook = root.Position,root.RightVector,root.UpVector,root.LookVector
							local pos = (subName == ".Position" and setVal) or Vector3.new((subName == ".Position.X" and setVal) or rootPos.X, (subName == ".Position.Y" and setVal) or rootPos.Y, (subName == ".Position.Z" and setVal) or rootPos.Z)
							local rightV = (subName == ".RightVector" and setVal) or Vector3.new((subName == ".RightVector.X" and setVal) or rootRight.X, (subName == ".RightVector.Y" and setVal) or rootRight.Y, (subName == ".RightVector.Z" and setVal) or rootRight.Z)
							local upV = (subName == ".UpVector" and setVal) or Vector3.new((subName == ".UpVector.X" and setVal) or rootUp.X, (subName == ".UpVector.Y" and setVal) or rootUp.Y, (subName == ".UpVector.Z" and setVal) or rootUp.Z)
							local lookV = (subName == ".LookVector" and setVal) or Vector3.new((subName == ".LookVector.X" and setVal) or rootLook.X, (subName == ".RightVector.Y" and setVal) or rootLook.Y, (subName == ".RightVector.Z" and setVal) or rootLook.Z)
							setVal = CFrame.fromMatrix(pos,rightV,upV,-lookV)
						elseif rootTypeName == "Rect" then
							local rootMin,rootMax = root.Min,root.Max
							local min = Vector2.new((subName == ".Min.X" and setVal) or rootMin.X, (subName == ".Min.Y" and setVal) or rootMin.Y)
							local max = Vector2.new((subName == ".Max.X" and setVal) or rootMax.X, (subName == ".Max.Y" and setVal) or rootMax.Y)
							setVal = Rect.new(min,max)
						elseif rootTypeName == "PhysicalProperties" then
							local rootProps = PhysicalProperties.new(obj.Material)
							local density = (subName == ".Density" and setVal) or (root and root.Density) or rootProps.Density
							local friction = (subName == ".Friction" and setVal) or (root and root.Friction) or rootProps.Friction
							local elasticity = (subName == ".Elasticity" and setVal) or (root and root.Elasticity) or rootProps.Elasticity
							local frictionWeight = (subName == ".FrictionWeight" and setVal) or (root and root.FrictionWeight) or rootProps.FrictionWeight
							local elasticityWeight = (subName == ".ElasticityWeight" and setVal) or (root and root.ElasticityWeight) or rootProps.ElasticityWeight
							setVal = PhysicalProperties.new(density,friction,elasticity,frictionWeight,elasticityWeight)
						elseif rootTypeName == "Ray" then
							local rootOrigin,rootDirection = root.Origin,root.Direction
							local origin = (subName == ".Origin" and setVal) or Vector3.new((subName == ".Origin.X" and setVal) or rootOrigin.X, (subName == ".Origin.Y" and setVal) or rootOrigin.Y, (subName == ".Origin.Z" and setVal) or rootOrigin.Z)
							local direction = (subName == ".Direction" and setVal) or Vector3.new((subName == ".Direction.X" and setVal) or rootDirection.X, (subName == ".Direction.Y" and setVal) or rootDirection.Y, (subName == ".Direction.Z" and setVal) or rootDirection.Z)
							setVal = Ray.new(origin,direction)
						elseif rootTypeName == "Faces" then
							local faces = {}
							local faceList = {"Back","Bottom","Front","Left","Right","Top"}
							for _,face in pairs(faceList) do
								local val
								if subName == "."..face then
									val = setVal
								else
									val = root[face]
								end
								if val then faces[#faces+1] = Enum.NormalId[face] end
							end
							setVal = Faces.new(unpack(faces))
						elseif rootTypeName == "Axes" then
							local axes = {}
							local axesList = {"X","Y","Z"}
							for _,axe in pairs(axesList) do
								local val
								if subName == "."..axe then
									val = setVal
								else
									val = root[axe]
								end
								if val then axes[#axes+1] = Enum.Axis[axe] end
							end
							setVal = Axes.new(unpack(axes))
						elseif rootTypeName == "NumberRange" then
							setVal = NumberRange.new(subName == ".Min" and setVal or root.Min, subName == ".Max" and setVal or root.Max)
						end
					end

					if typeName == "PhysicalProperties" and setVal then
						setVal = root or PhysicalProperties.new(obj.Material)
					end

					if prop.IsAttribute then
						setAttribute(obj,attributeName,setVal)
					else
						obj[propName] = setVal
					end
				end)
			end
		end

		if not noupdate then
			Properties.ComputeConflicts(prop)
		end
	end

	Properties.InitInputBox = function()
		inputBox = create({
			{1,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderSizePixel=0,Name="InputBox",Size=UDim2.new(0,200,0,22),Visible=false,ZIndex=2,}},
			{2,"TextBox",{BackgroundColor3=Color3.new(0.17647059261799,0.17647059261799,0.17647059261799),BackgroundTransparency=1,BorderColor3=Color3.new(0.062745101749897,0.51764708757401,1),BorderSizePixel=0,ClearTextOnFocus=false,Font=3,Parent={1},PlaceholderColor3=Color3.new(0.69803923368454,0.69803923368454,0.69803923368454),Position=UDim2.new(0,3,0,0),Size=UDim2.new(1,-6,1,0),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,TextXAlignment=0,ZIndex=2,}},
		})
		inputTextBox = inputBox.TextBox
		inputBox.BackgroundColor3 = Settings.Theme.TextBox
		inputBox.Parent = Properties.Window.GuiElems.Content.List

		inputTextBox.FocusLost:Connect(function()
			if not inputProp then return end

			local prop = inputProp
			inputProp = nil
			local val = Properties.StringToValue(prop,inputTextBox.Text)
			if val then Properties.SetProp(prop,val) else Properties.Refresh() end
		end)

		inputTextBox.Focused:Connect(function()
			inputTextBox.SelectionStart = 1
			inputTextBox.CursorPosition = #inputTextBox.Text + 1
		end)

		Lib.ViewportTextBox.convert(inputTextBox)
	end

	Properties.SetInputProp = function(prop,entryIndex,special)
		local typeData = prop.ValueType
		local typeName = typeData.Name
		local fullName = prop.Class.."."..prop.Name..(prop.SubName or "")
		local propObj = autoUpdateObjs[fullName]
		local propVal = Properties.GetPropVal(prop,propObj)

		if prop.Tags.ReadOnly then return end

		inputProp = prop
		if special then
			if special == "color" then
				if typeName == "Color3" then
					inputTextBox.Text = propVal and Properties.ValueToString(prop,propVal) or ""
					Properties.DisplayColorEditor(prop,propVal)
				elseif typeName == "BrickColor" then
					Properties.DisplayBrickColorEditor(prop,entryIndex,propVal)
				elseif typeName == "ColorSequence" then
					inputTextBox.Text = propVal and Properties.ValueToString(prop,propVal) or ""
					Properties.DisplayColorSequenceEditor(prop,propVal)
				end
			elseif special == "right" then
				if typeName == "NumberSequence" then
					inputTextBox.Text = propVal and Properties.ValueToString(prop,propVal) or ""
					Properties.DisplayNumberSequenceEditor(prop,propVal)
				elseif typeName == "ColorSequence" then
					inputTextBox.Text = propVal and Properties.ValueToString(prop,propVal) or ""
					Properties.DisplayColorSequenceEditor(prop,propVal)
				end
			end
		else
			if Properties.IsTextEditable(prop) then
				inputTextBox.Text = propVal and Properties.ValueToString(prop,propVal) or ""
				inputTextBox:CaptureFocus()
			elseif typeData.Category == "Enum" then
				Properties.DisplayEnumDropdown(entryIndex)
			elseif typeName == "BrickColor" then
				Properties.DisplayBrickColorEditor(prop,entryIndex,propVal)
			end
		end
		Properties.Refresh()
	end

	Properties.InitSearch = function()
		local searchBox = Properties.GuiElems.ToolBar.SearchFrame.SearchBox

		Lib.ViewportTextBox.convert(searchBox)

		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			Properties.SearchText = searchBox.Text
			Properties.Update()
			Properties.Refresh()
		end)
	end

	Properties.InitEntryStuff = function()
		Properties.EntryTemplate = create({
			{1,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.17647059261799,0.17647059261799,0.17647059261799),BorderColor3=Color3.new(0.1294117718935,0.1294117718935,0.1294117718935),Font=3,Name="Entry",Position=UDim2.new(0,1,0,1),Size=UDim2.new(0,250,0,22),Text="",TextSize=14,}},
			{2,"Frame",{BackgroundColor3=Color3.new(0.04313725605607,0.35294118523598,0.68627452850342),BackgroundTransparency=1,BorderColor3=Color3.new(0.33725491166115,0.49019610881805,0.73725491762161),BorderSizePixel=0,Name="NameFrame",Parent={1},Position=UDim2.new(0,20,0,0),Size=UDim2.new(1,-40,1,0),}},
			{3,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="PropName",Parent={2},Position=UDim2.new(0,2,0,0),Size=UDim2.new(1,-2,1,0),Text="Anchored",TextColor3=Color3.new(1,1,1),TextSize=14,TextTransparency=0.10000000149012,TextTruncate=1,TextXAlignment=0,}},
			{4,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,ClipsDescendants=true,Font=3,Name="Expand",Parent={2},Position=UDim2.new(0,-20,0,1),Size=UDim2.new(0,20,0,20),Text="",TextSize=14,Visible=false,}},
			{5,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://5642383285",ImageRectOffset=Vector2.new(144,16),ImageRectSize=Vector2.new(16,16),Name="Icon",Parent={4},Position=UDim2.new(0,2,0,2),ScaleType=4,Size=UDim2.new(0,16,0,16),}},
			{6,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=4,Name="ToggleAttributes",Parent={2},Position=UDim2.new(1,-85,0,0),Size=UDim2.new(0,85,0,22),Text="[SETTING: OFF]",TextColor3=Color3.new(1,1,1),TextSize=14,TextTransparency=0.10000000149012,Visible=false,}},
			{7,"Frame",{BackgroundColor3=Color3.new(0.04313725605607,0.35294118523598,0.68627452850342),BackgroundTransparency=1,BorderColor3=Color3.new(0.33725491166115,0.49019607901573,0.73725491762161),BorderSizePixel=0,Name="ValueFrame",Parent={1},Position=UDim2.new(1,-100,0,0),Size=UDim2.new(0,80,1,0),}},
			{8,"Frame",{BackgroundColor3=Color3.new(0.14117647707462,0.14117647707462,0.14117647707462),BorderColor3=Color3.new(0.33725491166115,0.49019610881805,0.73725491762161),BorderSizePixel=0,Name="Line",Parent={7},Position=UDim2.new(0,-1,0,0),Size=UDim2.new(0,1,1,0),}},
			{9,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="ColorButton",Parent={7},Size=UDim2.new(0,20,0,22),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,Visible=false,}},
			{10,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderColor3=Color3.new(0,0,0),Name="ColorPreview",Parent={9},Position=UDim2.new(0,5,0,6),Size=UDim2.new(0,10,0,10),}},
			{11,"UIGradient",{Parent={10},}},
			{12,"Frame",{BackgroundTransparency=1,Name="EnumArrow",Parent={7},Position=UDim2.new(1,-16,0,3),Size=UDim2.new(0,16,0,16),Visible=false,}},
			{13,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={12},Position=UDim2.new(0,8,0,9),Size=UDim2.new(0,1,0,1),}},
			{14,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={12},Position=UDim2.new(0,7,0,8),Size=UDim2.new(0,3,0,1),}},
			{15,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={12},Position=UDim2.new(0,6,0,7),Size=UDim2.new(0,5,0,1),}},
			{16,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="ValueBox",Parent={7},Position=UDim2.new(0,4,0,0),Size=UDim2.new(1,-8,1,0),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,TextTransparency=0.10000000149012,TextTruncate=1,TextXAlignment=0,}},
			{17,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="RightButton",Parent={7},Position=UDim2.new(1,-20,0,0),Size=UDim2.new(0,20,0,22),Text="...",TextColor3=Color3.new(1,1,1),TextSize=14,Visible=false,}},
			{18,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="SettingsButton",Parent={7},Position=UDim2.new(1,-20,0,0),Size=UDim2.new(0,20,0,22),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,Visible=false,}},
			{19,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="SoundPreview",Parent={7},Size=UDim2.new(1,0,1,0),Visible=false,}},
			{20,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="ControlButton",Parent={19},Size=UDim2.new(0,20,0,22),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,}},
			{21,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://5642383285",ImageRectOffset=Vector2.new(144,16),ImageRectSize=Vector2.new(16,16),Name="Icon",Parent={20},Position=UDim2.new(0,2,0,3),ScaleType=4,Size=UDim2.new(0,16,0,16),}},
			{22,"Frame",{BackgroundColor3=Color3.new(0.3137255012989,0.3137255012989,0.3137255012989),BorderSizePixel=0,Name="TimeLine",Parent={19},Position=UDim2.new(0,26,0.5,-1),Size=UDim2.new(1,-34,0,2),}},
			{23,"Frame",{BackgroundColor3=Color3.new(0.2352941185236,0.2352941185236,0.2352941185236),BorderColor3=Color3.new(0.1294117718935,0.1294117718935,0.1294117718935),Name="Slider",Parent={22},Position=UDim2.new(0,-4,0,-8),Size=UDim2.new(0,8,0,18),}},
			{24,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="EditAttributeButton",Parent={1},Position=UDim2.new(1,-20,0,0),Size=UDim2.new(0,20,0,22),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,}},
			{25,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://5034718180",ImageTransparency=0.20000000298023,Name="Icon",Parent={24},Position=UDim2.new(0,2,0,3),Size=UDim2.new(0,16,0,16),}},
			{26,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2352941185236,0.2352941185236,0.2352941185236),BorderSizePixel=0,Font=3,Name="RowButton",Parent={1},Size=UDim2.new(1,0,1,0),Text="Add Attribute",TextColor3=Color3.new(1,1,1),TextSize=14,TextTransparency=0.10000000149012,Visible=false,}},
			--{27,"UIStroke",{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=Color3.fromRGB(33,33,33),Thickness=1,Parent={1}}}
		})

		local fullNameFrame = Lib.Frame.new()
		local label = Lib.Label.new()
		label.Parent = fullNameFrame.Gui
		label.Position = UDim2.new(0,2,0,0)
		label.Size = UDim2.new(1,-4,1,0)
		fullNameFrame.Visible = false
		fullNameFrame.Parent = window.Gui
		
		if Settings.Window.Transparency and Settings.Window.Transparency > 0 then
			Properties.EntryTemplate.BackgroundTransparency = 0.75
		end


		Properties.FullNameFrame = fullNameFrame
		Properties.FullNameFrameAttach = Lib.AttachTo(fullNameFrame)
	end

	Properties.Init = function() -- TODO: MAKE BETTER
		local guiItems = create({
			{1,"Folder",{Name="Items",}},
			{2,"Frame",{BackgroundColor3=Color3.new(0.20392157137394,0.20392157137394,0.20392157137394),BorderSizePixel=0,Name="ToolBar",Parent={1},Size=UDim2.new(1,0,0,22),}},
			{3,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.1176470592618,0.1176470592618,0.1176470592618),BorderSizePixel=0,Name="SearchFrame",Parent={2},Position=UDim2.new(0,3,0,1),Size=UDim2.new(1,-6,0,18),}},
			{4,"TextBox",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,ClearTextOnFocus=false,Font=3,Name="SearchBox",Parent={3},PlaceholderColor3=Color3.new(0.39215689897537,0.39215689897537,0.39215689897537),PlaceholderText="Search properties",Position=UDim2.new(0,4,0,0),Size=UDim2.new(1,-24,0,18),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,TextXAlignment=0,}},
			{5,"UICorner",{CornerRadius=UDim.new(0,2),Parent={3},}},
			{6,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Reset",Parent={3},Position=UDim2.new(1,-17,0,1),Size=UDim2.new(0,16,0,16),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,}},
			{7,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://5034718129",ImageColor3=Color3.new(0.39215686917305,0.39215686917305,0.39215686917305),Parent={6},Size=UDim2.new(0,16,0,16),}},
			{8,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Refresh",Parent={2},Position=UDim2.new(1,-20,0,1),Size=UDim2.new(0,18,0,18),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,Visible=false,}},
			{9,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://5642310344",Parent={8},Position=UDim2.new(0,3,0,3),Size=UDim2.new(0,12,0,12),}},
			{10,"Frame",{BackgroundColor3=Color3.new(0.15686275064945,0.15686275064945,0.15686275064945),BorderSizePixel=0,Name="ScrollCorner",Parent={1},Position=UDim2.new(1,-16,1,-16),Size=UDim2.new(0,16,0,16),Visible=false,}},
			{11,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,ClipsDescendants=true,Name="List",Parent={1},Position=UDim2.new(0,0,0,23),Size=UDim2.new(1,0,1,-23),}},
		})

		-- Vars
		categoryOrder =  API.CategoryOrder
		for category,_ in next,categoryOrder do
			if not Properties.CollapsedCategories[category] then
				expanded["CAT_"..category] = true
			end
		end
		expanded["Sound.SoundId"] = true

		-- Init window
		window = Lib.Window.new()
		Properties.Window = window
		window:SetTitle("Properties")

		toolBar = guiItems.ToolBar
		propsFrame = guiItems.List

		Properties.GuiElems.ToolBar = toolBar
		Properties.GuiElems.PropsFrame = propsFrame

		Properties.InitEntryStuff()

		-- Window events
		window.GuiElems.Main:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if Properties.Window:IsContentVisible() then
				Properties.UpdateView()
				Properties.Refresh()
			end
		end)
		window.OnActivate:Connect(function()
			Properties.UpdateView()
			Properties.Update()
			Properties.Refresh()
		end)
		window.OnRestore:Connect(function()
			Properties.UpdateView()
			Properties.Update()
			Properties.Refresh()
		end)

		-- Init scrollbars
		scrollV = Lib.ScrollBar.new()		
		scrollV.WheelIncrement = 3
		scrollV.Gui.Position = UDim2.new(1,-16,0,23)
		scrollV:SetScrollFrame(propsFrame)
		scrollV.Scrolled:Connect(function()
			Properties.Index = scrollV.Index
			Properties.Refresh()
		end)

		scrollH = Lib.ScrollBar.new(true)
		scrollH.Increment = 5
		scrollH.WheelIncrement = 20
		scrollH.Gui.Position = UDim2.new(0,0,1,-16)
		scrollH.Scrolled:Connect(function()
			Properties.Refresh()
		end)

		-- Setup Gui
		window.GuiElems.Line.Position = UDim2.new(0,0,0,22)
		toolBar.Parent = window.GuiElems.Content
		propsFrame.Parent = window.GuiElems.Content
		guiItems.ScrollCorner.Parent = window.GuiElems.Content
		scrollV.Gui.Parent = window.GuiElems.Content
		scrollH.Gui.Parent = window.GuiElems.Content
		Properties.InitInputBox()
		Properties.InitSearch()
	end

	return Properties
end

-- TODO: Remove when open source
if gethsfuncs then
	_G.moduleData = {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
else
	return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end
end,
["Explorer"] = function()
--[[
	Explorer App Module
	
	The main explorer interface
]]

-- Common Locals
local Main,Lib,Apps,Settings -- Main Containers
local Explorer, Properties, ScriptViewer, ModelViewer, Notebook -- Major Apps
local API,RMD,env,service,plr,create,createSimple -- Main Locals

local function initDeps(data)
	Main = data.Main
	Lib = data.Lib
	Apps = data.Apps
	Settings = data.Settings

	API = data.API
	RMD = data.RMD
	env = data.env
	service = data.service
	plr = data.plr
	create = data.create
	createSimple = data.createSimple
end

local function initAfterMain()
	Explorer = Apps.Explorer
	Properties = Apps.Properties
	ScriptViewer = Apps.ScriptViewer
	ModelViewer = Apps.ModelViewer
	Notebook = Apps.Notebook
end

local function main()
	local Explorer = {}
	local tree,listEntries,explorerOrders,searchResults,specResults = {},{},{},{},{}
	local expanded
	local entryTemplate,treeFrame,toolBar,descendantAddedCon,descendantRemovingCon,itemChangedCon
	local ffa = game.FindFirstAncestorWhichIsA
	local getDescendants = game.GetDescendants
	local getTextSize = service.TextService.GetTextSize
	local updateDebounce,refreshDebounce = false,false
	local nilNode = {Obj = Instance.new("Folder")}
	local idCounter = 0
	local scrollV,scrollH,clipboard
	local renameBox,renamingNode,searchFunc
	local sortingEnabled,autoUpdateSearch
	local table,math = table,math
	local nilMap,nilCons = {},{}
	local connectSignal = game.DescendantAdded.Connect
	local addObject,removeObject,moveObject = nil,nil,nil

	local iconData
	local remote_blocklist = {} -- list of remotes beng blocked, k = the remote instance, v = their old function :3
	nodes = nodes or {}

	addObject = function(root)
		if nodes[root] then return end

		local isNil = false
		local rootParObj = ffa(root,"Instance")
		local par = nodes[rootParObj]

		-- Nil Handling
		if not par then
			if nilMap[root] then
				nilCons[root] = nilCons[root] or {
					connectSignal(root.ChildAdded,addObject),
					connectSignal(root.AncestryChanged,moveObject),
				}
				par = nilNode
				isNil = true
			else
				return
			end
		elseif nilMap[rootParObj] or par == nilNode then
			nilMap[root] = true
			nilCons[root] = nilCons[root] or {
				connectSignal(root.ChildAdded,addObject),
				connectSignal(root.AncestryChanged,moveObject),
			}
			isNil = true
		end

		local newNode = {Obj = root, Parent = par}
		nodes[root] = newNode

		-- Automatic sorting if expanded
		if sortingEnabled and expanded[par] and par.Sorted then
			local left,right = 1,#par
			local floor = math.floor
			local sorter = Explorer.NodeSorter
			local pos = (right == 0 and 1)

			if not pos then
				while true do
					if left >= right then
						if sorter(newNode,par[left]) then
							pos = left
						else
							pos = left+1
						end
						break
					end

					local mid = floor((left+right)/2)
					if sorter(newNode,par[mid]) then
						right = mid-1
					else
						left = mid+1
					end
				end
			end

			table.insert(par,pos,newNode)
		else
			par[#par+1] = newNode
			par.Sorted = nil
		end

		local insts = getDescendants(root)
		for i = 1,#insts do
			local obj = insts[i]
			if nodes[obj] then continue end -- Deferred

			local par = nodes[ffa(obj,"Instance")]
			if not par then continue end
			local newNode = {Obj = obj, Parent = par}
			nodes[obj] = newNode
			par[#par+1] = newNode

			-- Nil Handling
			if isNil then
				nilMap[obj] = true
				nilCons[obj] = nilCons[obj] or {
					connectSignal(obj.ChildAdded,addObject),
					connectSignal(obj.AncestryChanged,moveObject),
				}
			end
		end

		if searchFunc and autoUpdateSearch then
			searchFunc({newNode})
		end

		if not updateDebounce and Explorer.IsNodeVisible(par) then
			if expanded[par] then
				Explorer.PerformUpdate()
			elseif not refreshDebounce then
				Explorer.PerformRefresh()
			end
		end
	end

	removeObject = function(root)
		local node = nodes[root]
		if not node then return end

		-- Nil Handling
		if nilMap[node.Obj] then
			moveObject(node.Obj)
			return
		end

		local par = node.Parent
		if par then
			par.HasDel = true
		end

		local function recur(root)
			for i = 1,#root do
				local node = root[i]
				if not node.Del then
					nodes[node.Obj] = nil
					if #node > 0 then recur(node) end
				end
			end
		end
		recur(node)
		node.Del = true
		nodes[root] = nil

		if par and not updateDebounce and Explorer.IsNodeVisible(par) then
			if expanded[par] then
				Explorer.PerformUpdate()
			elseif not refreshDebounce then
				Explorer.PerformRefresh()
			end
		end
	end

	moveObject = function(obj)
		local node = nodes[obj]
		if not node then return end

		local oldPar = node.Parent
		local newPar = nodes[ffa(obj,"Instance")]
		if oldPar == newPar then return end

		-- Nil Handling
		if not newPar then
			if nilMap[obj] then
				newPar = nilNode
			else
				return
			end
		elseif nilMap[newPar.Obj] or newPar == nilNode then
			nilMap[obj] = true
			nilCons[obj] = nilCons[obj] or {
				connectSignal(obj.ChildAdded,addObject),
				connectSignal(obj.AncestryChanged,moveObject),
			}
		end

		if oldPar then
			local parPos = table.find(oldPar,node)
			if parPos then table.remove(oldPar,parPos) end
		end

		node.Id = nil
		node.Parent = newPar

		if sortingEnabled and expanded[newPar] and newPar.Sorted then
			local left,right = 1,#newPar
			local floor = math.floor
			local sorter = Explorer.NodeSorter
			local pos = (right == 0 and 1)

			if not pos then
				while true do
					if left >= right then
						if sorter(node,newPar[left]) then
							pos = left
						else
							pos = left+1
						end
						break
					end

					local mid = floor((left+right)/2)
					if sorter(node,newPar[mid]) then
						right = mid-1
					else
						left = mid+1
					end
				end
			end

			table.insert(newPar,pos,node)
		else
			newPar[#newPar+1] = node
			newPar.Sorted = nil
		end

		if searchFunc and searchResults[node] then
			local currentNode = node.Parent
			while currentNode and (not searchResults[currentNode] or expanded[currentNode] == 0) do
				expanded[currentNode] = true
				searchResults[currentNode] = true
				currentNode = currentNode.Parent
			end
		end

		if not updateDebounce and (Explorer.IsNodeVisible(newPar) or Explorer.IsNodeVisible(oldPar)) then
			if expanded[newPar] or expanded[oldPar] then
				Explorer.PerformUpdate()
			elseif not refreshDebounce then
				Explorer.PerformRefresh()
			end
		end
	end

	Explorer.ViewWidth = 0
	Explorer.Index = 0
	Explorer.EntryIndent = 20
	Explorer.RowHeight = service.UserInputService.TouchEnabled and 28 or 20
	Explorer.FreeWidth = 32
	Explorer.GuiElems = {}

	Explorer.InitRenameBox = function()
		renameBox = create({{1,"TextBox",{BackgroundColor3=Color3.new(0.17647059261799,0.17647059261799,0.17647059261799),BorderColor3=Color3.new(0.062745101749897,0.51764708757401,1),BorderMode=2,ClearTextOnFocus=false,Font=3,Name="RenameBox",PlaceholderColor3=Color3.new(0.69803923368454,0.69803923368454,0.69803923368454),Position=UDim2.new(0,26,0,2),Size=UDim2.new(0,200,0,16),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,TextXAlignment=0,Visible=false,ZIndex=2}}})

		renameBox.Parent = Explorer.Window.GuiElems.Content.List

		renameBox.FocusLost:Connect(function()
			if not renamingNode then return end

			pcall(function() renamingNode.Obj.Name = renameBox.Text end)
			renamingNode = nil
			Explorer.Refresh()
		end)

		renameBox.Focused:Connect(function()
			renameBox.SelectionStart = 1
			renameBox.CursorPosition = #renameBox.Text + 1
		end)
	end

	Explorer.SetRenamingNode = function(node)
		renamingNode = node
		renameBox.Text = tostring(node.Obj)
		renameBox:CaptureFocus()
		Explorer.Refresh()
	end

	Explorer.SetSortingEnabled = function(val)
		sortingEnabled = val
		Settings.Explorer.Sorting = val
	end

	Explorer.UpdateView = function()
		local maxNodes = math.ceil(treeFrame.AbsoluteSize.Y / Explorer.RowHeight)
		local maxX = treeFrame.AbsoluteSize.X
		local totalWidth = Explorer.ViewWidth + Explorer.FreeWidth

		scrollV.VisibleSpace = maxNodes
		scrollV.TotalSpace = #tree + 1
		scrollH.VisibleSpace = maxX
		scrollH.TotalSpace = totalWidth

		scrollV.Gui.Visible = #tree + 1 > maxNodes
		scrollH.Gui.Visible = totalWidth > maxX

		local oldSize = treeFrame.Size
		treeFrame.Size = UDim2.new(1,(scrollV.Gui.Visible and -16 or 0),1,(scrollH.Gui.Visible and -39 or -23))
		if oldSize ~= treeFrame.Size then
			Explorer.UpdateView()
		else
			scrollV:Update()
			scrollH:Update()

			renameBox.Size = UDim2.new(0,maxX-100,0,16)

			if scrollV.Gui.Visible and scrollH.Gui.Visible then
				scrollV.Gui.Size = UDim2.new(0,16,1,-39)
				scrollH.Gui.Size = UDim2.new(1,-16,0,16)
				Explorer.Window.GuiElems.Content.ScrollCorner.Visible = true
			else
				scrollV.Gui.Size = UDim2.new(0,16,1,-23)
				scrollH.Gui.Size = UDim2.new(1,0,0,16)
				Explorer.Window.GuiElems.Content.ScrollCorner.Visible = false
			end

			Explorer.Index = scrollV.Index
		end
	end

	Explorer.NodeSorter = function(a,b)
		if a.Del or b.Del then return false end -- Ghost node

		local aClass = a.Class
		local bClass = b.Class
		if not aClass then aClass = a.Obj.ClassName a.Class = aClass end
		if not bClass then bClass = b.Obj.ClassName b.Class = bClass end

		local aOrder = explorerOrders[aClass]
		local bOrder = explorerOrders[bClass]
		if not aOrder then aOrder = RMD.Classes[aClass] and tonumber(RMD.Classes[aClass].ExplorerOrder) or 9999 explorerOrders[aClass] = aOrder end
		if not bOrder then bOrder = RMD.Classes[bClass] and tonumber(RMD.Classes[bClass].ExplorerOrder) or 9999 explorerOrders[bClass] = bOrder end

		if aOrder ~= bOrder then
			return aOrder < bOrder
		else
			local aName,bName = tostring(a.Obj),tostring(b.Obj)
			if aName ~= bName then
				return aName < bName
			elseif aClass ~= bClass then
				return aClass < bClass
			else
				local aId = a.Id if not aId then aId = idCounter idCounter = (idCounter+0.001)%999999999 a.Id = aId end
				local bId = b.Id if not bId then bId = idCounter idCounter = (idCounter+0.001)%999999999 b.Id = bId end
				return aId < bId
			end
		end
	end

	Explorer.Update = function()
		table.clear(tree)
		local maxNameWidth,maxDepth,count = 0,1,1
		local nameCache = {}
		local font = Enum.Font.SourceSans
		local size = Vector2.new(math.huge,20)
		local useNameWidth = Settings.Explorer.UseNameWidth
		local tSort = table.sort
		local sortFunc = Explorer.NodeSorter
		local isSearching = (expanded == Explorer.SearchExpanded)
		local textServ = service.TextService

		local function recur(root,depth)
			if depth > maxDepth then maxDepth = depth end
			depth = depth + 1
			if sortingEnabled and not root.Sorted then
				tSort(root,sortFunc)
				root.Sorted = true
			end
			for i = 1,#root do
				local n = root[i]

				if (isSearching and not searchResults[n]) or n.Del then continue end

				if useNameWidth then
					local nameWidth = n.NameWidthLanguage == Main.GetUILanguage() and n.NameWidth or nil
					if not nameWidth then
						local objName = Main.DisplayObjectName(n.Obj)
						nameWidth = nameCache[objName]
						if not nameWidth then
							nameWidth = getTextSize(textServ,objName,14,font,size).X
							nameCache[objName] = nameWidth
						end
						n.NameWidth = nameWidth
						 n.NameWidthLanguage = Main.GetUILanguage()
					end
					if nameWidth > maxNameWidth then
						maxNameWidth = nameWidth
					end
				end

				tree[count] = n
				count = count + 1
				if expanded[n] and #n > 0 then
					recur(n,depth)
				end
			end
		end

		recur(nodes[game],1)

		-- Nil Instances
		if env.getnilinstances then
			if not (isSearching and not searchResults[nilNode]) then
				tree[count] = nilNode
				count = count + 1
				if expanded[nilNode] then
					recur(nilNode,2)
				end
			end
		end

		Explorer.MaxNameWidth = maxNameWidth
		Explorer.MaxDepth = maxDepth
		Explorer.ViewWidth = useNameWidth and Explorer.EntryIndent*maxDepth + maxNameWidth + 26 or Explorer.EntryIndent*maxDepth + 226
		Explorer.UpdateView()
	end

	Explorer.StartDrag = function(offX,offY,touchOwner)
		if Explorer.Dragging then return end
		for i,v in next, selection.List do
			local Obj = v.Obj
			if Obj.Parent == game or Obj:IsA("Player") then
				return
			end
		end
		Explorer.Dragging = true

		local dragTree = treeFrame:Clone()
		dragTree:ClearAllChildren()

		for i,v in pairs(listEntries) do
			local node = tree[i + Explorer.Index]
			if node and selection.Map[node] then
				local clone = v:Clone()
				clone.Active = false
				clone.Indent.Expand.Visible = false
				clone.Parent = dragTree
			end
		end

		local newGui = Instance.new("ScreenGui")
		newGui.DisplayOrder = Main.DisplayOrders.Menu
		dragTree.Parent = newGui
		Lib.ShowGui(newGui)

		local dragOutline = create({
			{1,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="DragSelect",Size=UDim2.new(1,0,1,0),}},
			{2,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Name="Line",Parent={1},Size=UDim2.new(1,0,0,1),ZIndex=2,}},
			{3,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Name="Line",Parent={1},Position=UDim2.new(0,0,1,-1),Size=UDim2.new(1,0,0,1),ZIndex=2,}},
			{4,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Name="Line",Parent={1},Size=UDim2.new(0,1,1,0),ZIndex=2,}},
			{5,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Name="Line",Parent={1},Position=UDim2.new(1,-1,0,0),Size=UDim2.new(0,1,1,0),ZIndex=2,}},
		})
		dragOutline.Parent = treeFrame

		local mouse = Main.Mouse or service.Players.LocalPlayer:GetMouse()
		local function position()
			return touchOwner and touchOwner.Position or Vector2.new(mouse.X,mouse.Y)
		end
		local function hits(entry)
			if touchOwner then return Lib.TouchGesture.inside(entry,position()) and Lib.TouchGesture.inside(treeFrame,position()) end
			return Lib.CheckMouseInGui(entry)
		end
		local function move()
			local pos = position()
			local posX = pos.X - offX
			local posY = pos.Y - offY
			dragTree.Position = UDim2.new(0,posX,0,posY)

			for i = 1,#listEntries do
				local entry = listEntries[i]
				if hits(entry) then
					dragOutline.Position = UDim2.new(0,entry.Indent.Position.X.Offset-scrollH.Index,0,entry.Position.Y.Offset)
					dragOutline.Size = UDim2.new(0,entry.Size.X.Offset-entry.Indent.Position.X.Offset,0,Explorer.RowHeight)
					dragOutline.Visible = true
					return
				end
			end
			dragOutline.Visible = false
		end
		move()

		local input = service.UserInputService
		local mouseEvent,releaseEvent,focusEvent
		local closed = false

		mouseEvent = input.InputChanged:Connect(function(input)
			if (touchOwner and input == touchOwner) or (not touchOwner and input.UserInputType == Enum.UserInputType.MouseMovement) then
				move()
			end
		end)

		local function cleanup()
			if closed then return false end
			closed = true
			if releaseEvent then releaseEvent:Disconnect() end
			if mouseEvent then mouseEvent:Disconnect() end
			if focusEvent then focusEvent:Disconnect() end
			newGui:Destroy()
			dragOutline:Destroy()
			Explorer.Dragging = false
			return true
		end
		focusEvent = input.WindowFocusReleased:Connect(cleanup)
		releaseEvent = input.InputEnded:Connect(function(input)
			if (touchOwner and input == touchOwner) or (not touchOwner and input.UserInputType == Enum.UserInputType.MouseButton1) then
				if not cleanup() or input.UserInputState == Enum.UserInputState.Cancel then return end

				for i = 1,#listEntries do
					if hits(listEntries[i]) then
						local node = tree[i + Explorer.Index]
						if node then
							if selection.Map[node] then return end
							local newPar = node.Obj
							local sList = selection.List
							for i = 1,#sList do
								local n = sList[i]
								pcall(function() n.Obj.Parent = newPar end)
							end
							Explorer.ViewNode(sList[1])
						end
						break
					end
				end
			end
		end)
		return cleanup
	end

	Explorer.NewListEntry = function(index)
		local newEntry = entryTemplate:Clone()
		newEntry.Position = UDim2.new(0,0,0,Explorer.RowHeight*(index-1))

		local isRenaming = false

		newEntry.InputBegan:Connect(function(input)
			local node = tree[index + Explorer.Index]
			if not node or selection.Map[node] or input.UserInputType ~= Enum.UserInputType.MouseMovement then return end

			newEntry.Indent.BackgroundColor3 = Settings.Theme.Button
			newEntry.Indent.BorderSizePixel = 0
			newEntry.Indent.BackgroundTransparency = 0
		end)

		newEntry.InputEnded:Connect(function(input)
			local node = tree[index + Explorer.Index]
			if not node or selection.Map[node] or input.UserInputType ~= Enum.UserInputType.MouseMovement then return end

			newEntry.Indent.BackgroundTransparency = 1
		end)

		newEntry.MouseButton1Down:Connect(function()

		end)

		newEntry.MouseButton1Up:Connect(function()

		end)

		newEntry.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputState == Enum.UserInputState.Begin and Lib.TouchGesture.inside(newEntry,input.Position) and not Lib.TouchGesture.inside(newEntry.Indent.Expand,input.Position) then
				local releaseEvent, mouseEvent

				local mouse = Main.Mouse or plr:GetMouse()
				local startX, startY

				if input.UserInputType == Enum.UserInputType.Touch then
					startX = input.Position.X
					startY = input.Position.Y
				else
					startX = mouse.X
					startY = mouse.Y
				end

				local listOffsetX = startX - treeFrame.AbsolutePosition.X
				local listOffsetY = startY - treeFrame.AbsolutePosition.Y

				releaseEvent = service.UserInputService.InputEnded:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						releaseEvent:Disconnect()
						mouseEvent:Disconnect()
					end
				end)

				mouseEvent = service.UserInputService.InputChanged:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement then
						local currentX, currentY

						if input.UserInputType == Enum.UserInputType.Touch then
							currentX = input.Position.X
							currentY = input.Position.Y
						else
							currentX = mouse.X
							currentY = mouse.Y
						end

						local deltaX = currentX - startX
						local deltaY = currentY - startY
						local dist = math.sqrt(deltaX^2 + deltaY^2)

						if dist > 5 then
							releaseEvent:Disconnect()
							mouseEvent:Disconnect()
							isRenaming = false
							Explorer.StartDrag(listOffsetX, listOffsetY)
						end
					end
				end)
			end
		end)

		newEntry.MouseButton2Down:Connect(function()

		end)

		newEntry.Indent.Expand.InputBegan:Connect(function(input)
			local node = tree[index + Explorer.Index]
			if not node or input.UserInputType ~= Enum.UserInputType.MouseMovement then return end

			if input.UserInputType == Enum.UserInputType.Touch then
				Explorer.MiscIcons:DisplayByKey(newEntry.Indent.Expand.Icon, expanded[node] and "Collapse_Over" or "Expand_Over")
			elseif input.UserInputType == Enum.UserInputType.MouseMovement then
				Explorer.MiscIcons:DisplayByKey(newEntry.Indent.Expand.Icon, expanded[node] and "Collapse_Over" or "Expand_Over")
			end
		end)

		newEntry.Indent.Expand.InputEnded:Connect(function(input)
			local node = tree[index + Explorer.Index]
			if not node or input.UserInputType ~= Enum.UserInputType.MouseMovement then return end

			if input.UserInputType == Enum.UserInputType.Touch then
				Explorer.MiscIcons:DisplayByKey(newEntry.Indent.Expand.Icon, expanded[node] and "Collapse" or "Expand")
			elseif input.UserInputType == Enum.UserInputType.MouseMovement then
				Explorer.MiscIcons:DisplayByKey(newEntry.Indent.Expand.Icon, expanded[node] and "Collapse" or "Expand")
			end
		end)

		local function toggleExpand()
			local node = tree[index + Explorer.Index]
			if not node or #node == 0 then return end

			expanded[node] = not expanded[node]
			Explorer.Update()
			Explorer.Refresh()
		end
		newEntry.Indent.Expand.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputState == Enum.UserInputState.Begin and Lib.TouchGesture.inside(newEntry.Indent.Expand,input.Position) then toggleExpand() end
		end)
		Lib.TouchGesture.bind(newEntry.Indent.Expand,service.UserInputService,{
			begin=function() return tree[index+Explorer.Index] end,
			tap=function(_,node) if node and node==tree[index+Explorer.Index] then toggleExpand() end end
		})

		newEntry.Parent = treeFrame
		return newEntry
	end

	Explorer.Refresh = function()
		local maxNodes = math.max(math.ceil((treeFrame.AbsoluteSize.Y) / Explorer.RowHeight), 0)	
		local renameNodeVisible = false
		local isa = game.IsA

		for i = 1,maxNodes do
			local entry = listEntries[i]
			if not listEntries[i] then entry = Explorer.NewListEntry(i) listEntries[i] = entry Explorer.ClickSystem:Add(entry) end

			local node = tree[i + Explorer.Index]
			if node then
				local obj = node.Obj
				local depth = Explorer.EntryIndent*Explorer.NodeDepth(node)

				entry.Visible = true
				entry.Position = UDim2.new(0,-scrollH.Index,0,entry.Position.Y.Offset)
				entry.Size = UDim2.new(0,Explorer.ViewWidth,0,Explorer.RowHeight)
				entry.Indent.EntryName.Text = Main.DisplayObjectName(node.Obj)
				entry.Indent.Position = UDim2.new(0,depth,0,0)
				entry.Indent.Size = UDim2.new(1,-depth,1,0)

				entry.Indent.EntryName.TextTruncate = (Settings.Explorer.UseNameWidth and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd)

				Explorer.MiscIcons:DisplayExplorerIcons(entry.Indent.Icon, obj.ClassName)

				if selection.Map[node] then
					entry.Indent.BackgroundColor3 = Settings.Theme.ListSelection
					entry.Indent.BorderSizePixel = 0
					entry.Indent.BackgroundTransparency = 0
				else
					if service.UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch and Lib.CheckMouseInGui(entry) then
						entry.Indent.BackgroundColor3 = Settings.Theme.Button
						entry.Indent.BackgroundTransparency = 0
					else
						entry.Indent.BackgroundTransparency = 1
					end
				end

				if node == renamingNode then
					renameNodeVisible = true
					renameBox.Position = UDim2.new(0,depth+25-scrollH.Index,0,entry.Position.Y.Offset+2)
					renameBox.Visible = true
				end

				if #node > 0 and expanded[node] ~= 0 then
					if service.UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch and Lib.CheckMouseInGui(entry.Indent.Expand) then
						Explorer.MiscIcons:DisplayByKey(entry.Indent.Expand.Icon, expanded[node] and "Collapse_Over" or "Expand_Over")
					else
						Explorer.MiscIcons:DisplayByKey(entry.Indent.Expand.Icon, expanded[node] and "Collapse" or "Expand")
					end
					entry.Indent.Expand.Visible = true
				else
					entry.Indent.Expand.Visible = false
				end
			else
				entry.Visible = false
			end
		end

		if not renameNodeVisible then
			renameBox.Visible = false
		end

		for i = maxNodes+1, #listEntries do
			Explorer.ClickSystem:Remove(listEntries[i])
			listEntries[i]:Destroy()
			listEntries[i] = nil
		end
	end

	Explorer.PerformUpdate = function(instant)
		updateDebounce = true
		Lib.FastWait(not instant and 0.1)
		if not updateDebounce then return end
		updateDebounce = false
		if not Explorer.Window:IsVisible() then return end
		Explorer.Update()
		Explorer.Refresh()
	end

	Explorer.ForceUpdate = function(norefresh)
		updateDebounce = false
		Explorer.Update()
		if not norefresh then Explorer.Refresh() end
	end

	Explorer.PerformRefresh = function()
		refreshDebounce = true
		Lib.FastWait(0.1)
		refreshDebounce = false
		if updateDebounce or not Explorer.Window:IsVisible() then return end
		Explorer.Refresh()
	end

	Explorer.IsNodeVisible = function(node)
		if not node then return end

		local curNode = node.Parent
		while curNode do
			if not expanded[curNode] then return false end
			curNode = curNode.Parent
		end
		return true
	end

	Explorer.NodeDepth = function(node)
		local depth = 0

		if node == nilNode then
			return 1
		end

		local curNode = node.Parent
		while curNode do
			if curNode == nilNode then depth = depth + 1 end
			curNode = curNode.Parent
			depth = depth + 1
		end
		return depth
	end

	Explorer.SetupConnections = function()
		if descendantAddedCon then descendantAddedCon:Disconnect() end
		if descendantRemovingCon then descendantRemovingCon:Disconnect() end
		if itemChangedCon then itemChangedCon:Disconnect() end

		if Main.Elevated then
			descendantAddedCon = game.DescendantAdded:Connect(addObject)
			descendantRemovingCon = game.DescendantRemoving:Connect(removeObject)
		else
			descendantAddedCon = game.DescendantAdded:Connect(function(obj) pcall(addObject,obj) end)
			descendantRemovingCon = game.DescendantRemoving:Connect(function(obj) pcall(removeObject,obj) end)
		end

		if Settings.Explorer.UseNameWidth then
			itemChangedCon = game.ItemChanged:Connect(function(obj,prop)
				if prop == "Parent" and nodes[obj] then
					moveObject(obj)
				elseif prop == "Name" and nodes[obj] then
					nodes[obj].NameWidth = nil
				end
			end)
		else
			itemChangedCon = game.ItemChanged:Connect(function(obj,prop)
				if prop == "Parent" and nodes[obj] then
					moveObject(obj)
				end
			end)
		end
	end

	Explorer.ViewNode = function(node)
		if not node then return end

		Explorer.MakeNodeVisible(node)
		Explorer.ForceUpdate(true)
		local visibleSpace = scrollV.VisibleSpace

		for i,v in next,tree do
			if v == node then
				local relative = i - 1
				if Explorer.Index > relative then
					scrollV.Index = relative
				elseif Explorer.Index + visibleSpace - 1 <= relative then
					scrollV.Index = relative - visibleSpace + 2
				end
			end
		end

		scrollV:Update() Explorer.Index = scrollV.Index
		Explorer.Refresh()
	end

	Explorer.ViewObj = function(obj)
		Explorer.ViewNode(nodes[obj])
	end

	Explorer.MakeNodeVisible = function(node,expandRoot)
		if not node then return end

		local hasExpanded = false

		if expandRoot and not expanded[node] then
			expanded[node] = true
			hasExpanded = true
		end

		local currentNode = node.Parent
		while currentNode do
			hasExpanded = true
			expanded[currentNode] = true
			currentNode = currentNode.Parent
		end

		if hasExpanded and not updateDebounce then
			coroutine.wrap(Explorer.PerformUpdate)(true)
		end
	end

	Explorer.ShowRightClick = function(MousePos)
		local Mouse = MousePos or Main.Mouse
		local context = Explorer.RightClickContext
		local absoluteSize = context.Gui.AbsoluteSize
		context.MaxHeight = (absoluteSize.Y <= 600 and (absoluteSize.Y - 40)) or nil
		context:Clear()

		local sList = selection.List
		local sMap = selection.Map
		local emptyClipboard = #clipboard == 0
		local presentClasses = {}
		local apiClasses = API.Classes

		for i = 1, #sList do
			local node = sList[i]
			local class = node.Class
			local obj = node.Obj

			if not presentClasses.isViableDecompileScript then
				presentClasses.isViableDecompileScript = env.isViableDecompileScript(obj)
			end
			if not class then
				class = obj.ClassName
				node.Class = class
			end

			local curClass = apiClasses[class]
			while curClass and not presentClasses[curClass.Name] do
				presentClasses[curClass.Name] = true
				curClass = curClass.Superclass
			end
		end

		context:AddRegistered("CUT")
		context:AddRegistered("COPY")
		context:AddRegistered("PASTE", emptyClipboard)
		context:AddRegistered("DUPLICATE")
		context:AddRegistered("DELETE")
		context:AddRegistered("DELETE_CHILDREN", #sList ~= 1)
		context:AddRegistered("RENAME", #sList ~= 1)

		context:AddDivider()
		context:AddRegistered("GROUP")
		context:AddRegistered("UNGROUP")
		context:AddRegistered("SELECT_CHILDREN")
		context:AddRegistered("JUMP_TO_PARENT")
		context:AddRegistered("EXPAND_ALL")
		context:AddRegistered("COLLAPSE_ALL")

		context:AddDivider()

		if expanded == Explorer.SearchExpanded then context:AddRegistered("CLEAR_SEARCH_AND_JUMP_TO") end
		if env.setclipboard then context:AddRegistered("COPY_PATH") end
		context:AddRegistered("INSERT_OBJECT")
		context:AddRegistered("SAVE_INST")
		-- context:AddRegistered("CALL_FUNCTION")
		-- context:AddRegistered("VIEW_CONNECTIONS")
		-- context:AddRegistered("GET_REFERENCES")
		context:AddRegistered("COPY_API_PAGE")

		context:QueueDivider()

		if presentClasses["BasePart"] or presentClasses["Model"] then
			context:AddRegistered("TELEPORT_TO")
			context:AddRegistered("VIEW_OBJECT")
			context:AddRegistered("3DVIEW_MODEL")
		end
		if presentClasses["Tween"] then context:AddRegistered("PLAY_TWEEN") end
		if presentClasses["Animation"] then
			context:AddRegistered("LOAD_ANIMATION")
			context:AddRegistered("STOP_ANIMATION")
		end

		if presentClasses["TouchTransmitter"] then context:AddRegistered("FIRE_TOUCHTRANSMITTER", firetouchinterest == nil) end
		if presentClasses["ClickDetector"] then context:AddRegistered("FIRE_CLICKDETECTOR", fireclickdetector == nil) end
		if presentClasses["ProximityPrompt"] then context:AddRegistered("FIRE_PROXIMITYPROMPT", fireproximityprompt == nil) end
		
		
		if presentClasses["RemoteEvent"] then context:AddRegistered("BLOCK_REMOTE", env.hookfunction == nil) end
		if presentClasses["RemoteEvent"] then context:AddRegistered("UNBLOCK_REMOTE", env.hookfunction == nil) end
		
		if presentClasses["RemoteFunction"] then context:AddRegistered("BLOCK_REMOTE", env.hookfunction == nil) end
		if presentClasses["RemoteFunction"] then context:AddRegistered("UNBLOCK_REMOTE", env.hookfunction == nil) end

		if presentClasses["UnreliableRemoteEvent"] then context:AddRegistered("BLOCK_REMOTE", env.hookfunction == nil) end
		if presentClasses["UnreliableRemoteEvent"] then context:AddRegistered("UNBLOCK_REMOTE", env.hookfunction == nil) end
		
		
		if presentClasses["BindableEvent"] then context:AddRegistered("BLOCK_REMOTE", env.hookfunction == nil) end
		if presentClasses["BindableEvent"] then context:AddRegistered("UNBLOCK_REMOTE", env.hookfunction == nil) end
		
		if presentClasses["BindableFunction"] then context:AddRegistered("BLOCK_REMOTE", env.hookfunction == nil) end
		if presentClasses["BindableFunction"] then context:AddRegistered("UNBLOCK_REMOTE", env.hookfunction == nil) end
		
		
		
		if presentClasses["Player"] then context:AddRegistered("SELECT_CHARACTER")context:AddRegistered("VIEW_PLAYER") end
		if presentClasses["Players"] then
			context:AddRegistered("SELECT_LOCAL_PLAYER")
			context:AddRegistered("SELECT_ALL_CHARACTERS")
		end

		if presentClasses["LuaSourceContainer"] then
			context:AddRegistered("VIEW_SCRIPT", not presentClasses.isViableDecompileScript or env.decompile == nil)
			context:AddRegistered("DUMP_FUNCTIONS", not presentClasses.isViableDecompileScript or env.getupvalues == nil or env.getconstants == nil)
			context:AddRegistered("SAVE_SCRIPT", not presentClasses.isViableDecompileScript or env.decompile == nil or env.writefile == nil)
			context:AddRegistered("SAVE_BYTECODE", not presentClasses.isViableDecompileScript or env.getscriptbytecode == nil or env.writefile == nil)

		end

		if sMap[nilNode] then
			context:AddRegistered("REFRESH_NIL")
			context:AddRegistered("HIDE_NIL")
		end

		Explorer.LastRightClickX, Explorer.LastRightClickY = Mouse.X, Mouse.Y
		context:Show(Mouse.X, Mouse.Y)
	end

	Explorer.InitRightClick = function()
		local context = Lib.ContextMenu.new()

		context:Register("CUT",{Name = "Cut", IconMap = Explorer.MiscIcons, Icon = "Cut", DisabledIcon = "Cut_Disabled", Shortcut = "Ctrl+Z", OnClick = function()
			local destroy,clone = game.Destroy,game.Clone
			local sList,newClipboard = selection.List,{}
			local count = 1
			for i = 1,#sList do
				local inst = sList[i].Obj
				local s,cloned = pcall(clone,inst)
				if s and cloned then
					newClipboard[count] = cloned
					count = count + 1
				end
				pcall(destroy,inst)
			end
			clipboard = newClipboard
			selection:Clear()
		end})

		context:Register("COPY",{Name = "Copy", IconMap = Explorer.MiscIcons, Icon = "Copy", DisabledIcon = "Copy_Disabled", Shortcut = "Ctrl+C", OnClick = function()
			local clone = game.Clone
			local sList,newClipboard = selection.List,{}
			local count = 1
			for i = 1,#sList do
				local inst = sList[i].Obj
				local s,cloned = pcall(clone,inst)
				if s and cloned then
					newClipboard[count] = cloned
					count = count + 1
				end
			end
			clipboard = newClipboard
		end})

		context:Register("PASTE",{Name = "Paste Into", IconMap = Explorer.MiscIcons, Icon = "Paste", DisabledIcon = "Paste_Disabled", Shortcut = "Ctrl+Shift+V", OnClick = function()
			local sList = selection.List
			local newSelection = {}
			local count = 1
			for i = 1,#sList do
				local node = sList[i]
				local inst = node.Obj
				Explorer.MakeNodeVisible(node,true)
				for c = 1,#clipboard do
					local cloned = clipboard[c]:Clone()
					if cloned then
						cloned.Parent = inst
						local clonedNode = nodes[cloned]
						if clonedNode then newSelection[count] = clonedNode count = count + 1 end
					end
				end
			end
			selection:SetTable(newSelection)

			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			end
		end})

		context:Register("DUPLICATE",{Name = "Duplicate", IconMap = Explorer.MiscIcons, Icon = "Copy", DisabledIcon = "Copy_Disabled", Shortcut = "Ctrl+D", OnClick = function()
			local clone = game.Clone
			local sList = selection.List
			local newSelection = {}
			local count = 1
			for i = 1,#sList do
				local node = sList[i]
				local inst = node.Obj
				local instPar = node.Parent and node.Parent.Obj
				Explorer.MakeNodeVisible(node)
				local s,cloned = pcall(clone,inst)
				if s and cloned then
					cloned.Parent = instPar
					local clonedNode = nodes[cloned]
					if clonedNode then newSelection[count] = clonedNode count = count + 1 end
				end
			end

			selection:SetTable(newSelection)
			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			end
		end})

		context:Register("DELETE",{Name = "Delete", IconMap = Explorer.MiscIcons, Icon = "Delete", DisabledIcon = "Delete_Disabled", Shortcut = "Del", OnClick = function()
			local destroy = game.Destroy
			local sList = selection.List
			for i = 1,#sList do
				pcall(destroy,sList[i].Obj)
			end
			selection:Clear()
		end})
		
		context:Register("DELETE_CHILDREN",{Name = "Delete Children", IconMap = Explorer.MiscIcons, Icon = "Delete", DisabledIcon = "Delete_Disabled", Shortcut = "Shift+Del", OnClick = function()
			local sList = selection.List
			for i = 1,#sList do
				pcall(sList[i].Obj.ClearAllChildren,sList[i].Obj)
			end
			selection:Clear()
		end})
		context:Register("RENAME",{Name = "Rename", IconMap = Explorer.MiscIcons, Icon = "Rename", DisabledIcon = "Rename_Disabled", Shortcut = "F2", OnClick = function()
			local sList = selection.List
			if sList[1] then
				Explorer.SetRenamingNode(sList[1])
			end
		end})

		context:Register("GROUP",{Name = "Group", IconMap = Explorer.MiscIcons, Icon = "Group", DisabledIcon = "Group_Disabled", Shortcut = "Ctrl+G", OnClick = function()
			local sList = selection.List
			if #sList == 0 then return end

			local model = Instance.new("Model",sList[#sList].Obj.Parent)
			for i = 1,#sList do
				pcall(function() sList[i].Obj.Parent = model end)
			end

			if nodes[model] then
				selection:Set(nodes[model])
				Explorer.ViewNode(nodes[model])
			end
		end})

		context:Register("UNGROUP",{Name = "Ungroup", IconMap = Explorer.MiscIcons, Icon = "Ungroup", DisabledIcon = "Ungroup_Disabled", Shortcut = "Ctrl+U", OnClick = function()
			local newSelection = {}
			local count = 1
			local isa = game.IsA

			local function ungroup(node)
				local par = node.Parent.Obj
				local ch = {}
				local chCount = 1

				for i = 1,#node do
					local n = node[i]
					newSelection[count] = n
					ch[chCount] = n
					count = count + 1
					chCount = chCount + 1
				end

				for i = 1,#ch do
					pcall(function() ch[i].Obj.Parent = par end)
				end

				node.Obj:Destroy()
			end

			for i,v in next,selection.List do
				if isa(v.Obj,"Model") then
					ungroup(v)
				end
			end

			selection:SetTable(newSelection)
			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			end
		end})

		context:Register("SELECT_CHILDREN",{Name = "Select Children", IconMap = Explorer.MiscIcons, Icon = "SelectChildren", DisabledIcon = "SelectChildren_Disabled", OnClick = function()
			local newSelection = {}
			local count = 1
			local sList = selection.List

			for i = 1,#sList do
				local node = sList[i]
				for ind = 1,#node do
					local cNode = node[ind]
					if ind == 1 then Explorer.MakeNodeVisible(cNode) end

					newSelection[count] = cNode
					count = count + 1
				end
			end

			selection:SetTable(newSelection)
			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			else
				Explorer.Refresh()
			end
		end})

		context:Register("JUMP_TO_PARENT",{Name = "Jump to Parent", IconMap = Explorer.MiscIcons, Icon = "JumpToParent", OnClick = function()
			local newSelection = {}
			local count = 1
			local sList = selection.List

			for i = 1,#sList do
				local node = sList[i]
				if node.Parent then
					newSelection[count] = node.Parent
					count = count + 1
				end
			end

			selection:SetTable(newSelection)
			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			else
				Explorer.Refresh()
			end
		end})

		context:Register("TELEPORT_TO",{Name = "Teleport To", IconMap = Explorer.MiscIcons, Icon = "TeleportTo", OnClick = function()
			local sList = selection.List
			local plrRP = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")

			if not plrRP then return end

			for _,node in next, sList do
				local Obj = node.Obj

				if Obj:IsA("BasePart") then
					if Obj.CanCollide then
						plr.Character:MoveTo(Obj.Position)
					else
						plrRP.CFrame = CFrame.new(Obj.Position + Settings.Explorer.TeleportToOffset)
					end
					break
				elseif Obj:IsA("Model") then
					if Obj.PrimaryPart then
						if Obj.PrimaryPart.CanCollide then
							plr.Character:MoveTo(Obj.PrimaryPart.Position)
						else
							plrRP.CFrame = CFrame.new(Obj.PrimaryPart.Position + Settings.Explorer.TeleportToOffset)
						end
						break
					else
						local part = Obj:FindFirstChildWhichIsA("BasePart", true)
						if part and nodes[part] then
							if part.CanCollide then
								plr.Character:MoveTo(part.Position)
							else
								plrRP.CFrame = CFrame.new(part.Position + Settings.Explorer.TeleportToOffset)
							end
							break
						elseif Obj.WorldPivot then
							plrRP.CFrame = Obj.WorldPivot
						end
					end
				end
			end
		end})

		local OldAnimation
		context:Register("PLAY_TWEEN",{Name = "Play Tween", IconMap = Explorer.MiscIcons, Icon = "Play", OnClick = function()
			local sList = selection.List

			for i = 1, #sList do
				local node = sList[i]
				local Obj = node.Obj

				if Obj:IsA("Tween") then Obj:Play() end
			end
		end})

		local OldAnimation
		context:Register("LOAD_ANIMATION",{Name = "Load Animation", IconMap = Explorer.MiscIcons, Icon = "Play", OnClick = function()
			local sList = selection.List

			local Humanoid = plr.Character and plr.Character:FindFirstChild("Humanoid")
			if not Humanoid then return end

			for i = 1, #sList do
				local node = sList[i]
				local Obj = node.Obj

				if Obj:IsA("Animation") then
					if OldAnimation then OldAnimation:Stop() end
					OldAnimation = Humanoid:LoadAnimation(Obj)
					OldAnimation:Play()
					break
				end
			end
		end})

		context:Register("STOP_ANIMATION",{Name = "Stop Animation", IconMap = Explorer.MiscIcons, Icon = "Pause", OnClick = function()
			local sList = selection.List

			local Humanoid = plr.Character and plr.Character:FindFirstChild("Humanoid")
			if not Humanoid then return end

			for i = 1, #sList do
				local node = sList[i]
				local Obj = node.Obj

				if Obj:IsA("Animation") then
					if OldAnimation then OldAnimation:Stop() end
					Humanoid:LoadAnimation(Obj):Stop()
					break
				end
			end
		end})

		context:Register("EXPAND_ALL",{Name = "Expand All", OnClick = function()
			local sList = selection.List

			local function expand(node)
				expanded[node] = true
				for i = 1,#node do
					if #node[i] > 0 then
						expand(node[i])
					end
				end
			end

			for i = 1,#sList do
				expand(sList[i])
			end

			Explorer.ForceUpdate()
		end})

		context:Register("COLLAPSE_ALL",{Name = "Collapse All", OnClick = function()
			local sList = selection.List

			local function expand(node)
				expanded[node] = nil
				for i = 1,#node do
					if #node[i] > 0 then
						expand(node[i])
					end
				end
			end

			for i = 1,#sList do
				expand(sList[i])
			end

			Explorer.ForceUpdate()
		end})

		context:Register("CLEAR_SEARCH_AND_JUMP_TO",{Name = "Clear Search and Jump to", OnClick = function()
			local newSelection = {}
			local count = 1
			local sList = selection.List

			for i = 1,#sList do
				newSelection[count] = sList[i]
				count = count + 1
			end

			selection:SetTable(newSelection)
			Explorer.ClearSearch()
			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			end
		end})

		-- this code is very bad but im lazy and it works so cope
		local clth = function(str)
			if str:sub(1, 28) == "game:GetService(\"Workspace\")" then str = str:gsub("game:GetService%(\"Workspace\"%)", "workspace", 1) end
			if str:sub(1, 27 + #plr.Name) == "game:GetService(\"Players\")." .. plr.Name then str = str:gsub("game:GetService%(\"Players\"%)." .. plr.Name, "game:GetService(\"Players\").LocalPlayer", 1) end
			return str
		end

		context:Register("COPY_PATH",{Name = "Copy Path", IconMap = Explorer.LegacyClassIcons, Icon = 50, OnClick = function()
			local sList = selection.List
			if #sList == 1 then
				env.setclipboard(clth(Explorer.GetInstancePath(sList[1].Obj)))
			elseif #sList > 1 then
				local resList = {"{"}
				local count = 2
				for i = 1,#sList do
					local path = "\t"..clth(Explorer.GetInstancePath(sList[i].Obj))..","
					if #path > 0 then
						resList[count] = path
						count = count+1
					end
				end
				resList[count] = "}"
				env.setclipboard(table.concat(resList,"\n"))
			end
		end})

		context:Register("INSERT_OBJECT",{Name = "Insert Object", IconMap = Explorer.MiscIcons, Icon = "InsertObject", OnClick = function()
			local mouse = Main.Mouse
			local x,y = Explorer.LastRightClickX or mouse.X, Explorer.LastRightClickY or mouse.Y
			Explorer.InsertObjectContext:Show(x,y)
		end})

		--[[context:Register("CALL_FUNCTION",{Name = "Call Function", IconMap = Explorer.ClassIcons, Icon = 66, OnClick = function()

		end})

		context:Register("GET_REFERENCES",{Name = "Get Lua References", IconMap = Explorer.ClassIcons, Icon = 34, OnClick = function()

		end})]]

		context:Register("SAVE_INST",{Name = "Save to File", IconMap = Explorer.MiscIcons, Icon = "Save", OnClick = function()
			local sList = selection.List
			if #sList == 1 then
				Lib.SaveAsPrompt("Place_"..game.PlaceId.."_"..sList[1].Obj.ClassName.."_"..sList[1].Obj.Name.."_"..os.time(), function(filename)
					env.saveinstance(sList[1].Obj, filename, {
						Decompile = true,
						RemovePlayerCharacters = false
					})
				end)
			elseif #sList > 1 then
				for i = 1,#sList do
					-- sList[i].Obj.Name.." ("..sList[1].Obj.ClassName..")"
					-- "Place_"..game.PlaceId.."_"..sList[1].Obj.ClassName.."_"..sList[i].Obj.Name.."_"..os.time()
					Lib.SaveAsPrompt("Place_"..game.PlaceId.."_"..sList[i].Obj.ClassName.."_"..sList[i].Obj.Name.."_"..os.time(), function(filename)
						env.saveinstance(sList[i].Obj, filename, {
							Decompile = true,
							RemovePlayerCharacters = false
						})
					end)
					
					task.wait(0.1)
				end
			end
		end})

        --[[context:Register("VIEW_CONNECTIONS",{Name = "View Connections", OnClick = function()
            
        end})]]
		local ClassFire = {
			RemoteEvent = "FireServer",
			RemoteFunction = "InvokeServer",
			UnreliableRemoteEvent = "FireServer",

			BindableRemote = "Fire",
			BindableFunction = "Invoke",
		}
		context:Register("BLOCK_REMOTE",{Name = "Block From Firing", IconMap = Explorer.MiscIcons, Icon = "Delete", DisabledIcon = "Empty", OnClick = function()
			local sList = selection.List
			for i, list in sList do
				local obj = list.Obj
				if not remote_blocklist[obj] then
					local functionToHook = ClassFire[obj.ClassName]
					remote_blocklist[obj] = true
					local old; old = env.hookmetamethod((oldgame or game), "__namecall", function(self, ...)
						if remote_blocklist[obj] and self == obj and getnamecallmethod() == functionToHook then
							return nil
						end
						return old(self,...)
					end)
					if Settings.RemoteBlockWriteAttribute then
						obj:SetAttribute("IsBlocked", true)
					end
					--print("blocking ",functionToHook)
				end
			end
		end})
		
		context:Register("UNBLOCK_REMOTE",{Name = "Unblock", IconMap = Explorer.MiscIcons, Icon = "Play", DisabledIcon = "Empty", OnClick = function()
			local sList = selection.List
			for i, list in sList do
				local obj = list.Obj
				if remote_blocklist[obj] then
					remote_blocklist[obj] = nil
					if Settings.RemoteBlockWriteAttribute then
						list.Obj:SetAttribute("IsBlocked", false)
					end
					--print("unblocking ",functionToHook)
				end
			end
		end})

		context:Register("COPY_API_PAGE",{Name = "Copy Roblox API Page URL", IconMap = Explorer.MiscIcons, Icon = "Reference", OnClick = function()
			local sList = selection.List
			if #sList == 1 then
				env.setclipboard(
					"https://create.roblox.com/docs/reference/engine/classes/"..sList[1].Obj.ClassName
				)
			end
		end})

		context:Register("3DVIEW_MODEL",{Name = "3D Preview Object", IconMap = Explorer.LegacyClassIcons, Icon = 54, OnClick = function()
			local sList = selection.List
			local isa = game.IsA
			
			if #sList == 1 then
				if isa(sList[1].Obj,"BasePart") or isa(sList[1].Obj,"Model") then
					ModelViewer.ViewModel(sList[1].Obj)
					return
				end
			end
		end})
		
		context:Register("VIEW_OBJECT",{Name = "View Object (Right click to reset)", IconMap = Explorer.LegacyClassIcons, Icon = 5, OnClick = function()
			local sList = selection.List
			local isa = game.IsA

			for i = 1,#sList do
				local node = sList[i]

				if isa(node.Obj,"BasePart") or isa(node.Obj,"Model") then
					workspace.CurrentCamera.CameraSubject = node.Obj
					break
				end
			end
		end, OnRightClick = function()
			workspace.CurrentCamera.CameraSubject = plr.Character
		end})

		context:Register("VIEW_SCRIPT",{Name = "View Script", IconMap = Explorer.MiscIcons, Icon = "ViewScript", DisabledIcon = "Empty", OnClick = function()
			local scr = selection.List[1] and selection.List[1].Obj
			if scr then ScriptViewer.ViewScript(scr) end
		end})
		context:Register("DUMP_FUNCTIONS",{Name = "Dump Functions", IconMap = Explorer.MiscIcons, Icon = "SelectChildren", DisabledIcon = "Empty", OnClick = function()
			local scr = selection.List[1] and selection.List[1].Obj
			if scr then ScriptViewer.DumpFunctions(scr) end
		end})

		context:Register("FIRE_TOUCHTRANSMITTER",{Name = "Fire TouchTransmitter", OnClick = function()
			local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			if not hrp then return end
			for _, v in ipairs(selection.List) do if v.Obj and v.Obj:IsA("TouchTransmitter") then firetouchinterest(hrp, v.Obj.Parent, 0) end end
		end})

		context:Register("FIRE_CLICKDETECTOR",{Name = "Fire ClickDetector", OnClick = function()
			local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			if not hrp then return end
			for _, v in ipairs(selection.List) do if v.Obj and v.Obj:IsA("ClickDetector") then fireclickdetector(v.Obj) end end
		end})

		context:Register("FIRE_PROXIMITYPROMPT",{Name = "Fire ProximityPrompt", OnClick = function()
			local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			if not hrp then return end
			for _, v in ipairs(selection.List) do if v.Obj and v.Obj:IsA("ProximityPrompt") then fireproximityprompt(v.Obj) end end
		end})

		context:Register("VIEW_SCRIPT",{Name = "View Script", IconMap = Explorer.MiscIcons, Icon = "ViewScript", DisabledIcon = "Empty", OnClick = function()
			local scr = selection.List[1] and selection.List[1].Obj
			if scr then ScriptViewer.ViewScript(scr) end
		end})

		context:Register("SAVE_SCRIPT",{Name = "Save Script", IconMap = Explorer.MiscIcons, Icon = "Save", DisabledIcon = "Empty", OnClick = function()
			for _, v in next, selection.List do
				if v.Obj:IsA("LuaSourceContainer") and env.isViableDecompileScript(v.Obj) then
					local success, source = pcall(env.decompile, v.Obj)
					if not success or not source then source = ("-- DEX - %s failed to decompile %s"):format(env.executor, v.Obj.ClassName) end
					local fileName = ("%s_%s_%i_Source.txt"):format(env.parsefile(v.Obj.Name), v.Obj.ClassName, game.PlaceId)
					--env.writefile(fileName, source)
					Lib.SaveAsPrompt(fileName, source)
					
					task.wait(0.2)
				end
			end
		end})

		context:Register("SAVE_BYTECODE",{Name = "Save Script Bytecode", IconMap = Explorer.MiscIcons, Icon = "Save", DisabledIcon = "Empty", OnClick = function()
			for _, v in next, selection.List do
				if v.Obj:IsA("LuaSourceContainer") and env.isViableDecompileScript(v.Obj) then
					local success, bytecode = pcall(env.getscriptbytecode, v.Obj)
					if success and type(bytecode) == "string" then
						local fileName = ("%s_%s_%i_Bytecode.txt"):format(env.parsefile(v.Obj.Name), v.Obj.ClassName, game.PlaceId)
						--env.writefile(fileName, bytecode)
						Lib.SaveAsPrompt(fileName, bytecode)
						task.wait(0.2)
					end
				end
			end
		end})

		context:Register("SELECT_CHARACTER",{Name = "Select Character", IconMap = Explorer.LegacyClassIcons, Icon = 9, OnClick = function()
			local newSelection = {}
			local count = 1
			local sList = selection.List
			local isa = game.IsA

			for i = 1,#sList do
				local node = sList[i]
				if isa(node.Obj,"Player") and nodes[node.Obj.Character] then
					newSelection[count] = nodes[node.Obj.Character]
					count = count + 1
				end
			end

			selection:SetTable(newSelection)
			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			else
				Explorer.Refresh()
			end
		end})

		context:Register("VIEW_PLAYER",{Name = "View Player", IconMap = Explorer.LegacyClassIcons, Icon = 5, OnClick = function()
			local newSelection = {}
			local count = 1
			local sList = selection.List
			local isa = game.IsA

			for i = 1,#sList do
				local node = sList[i]
				local Obj = node.Obj
				if Obj:IsA("Player") and Obj.Character then
					workspace.CurrentCamera.CameraSubject = Obj.Character
					break
				end
			end
		end})

		context:Register("SELECT_LOCAL_PLAYER",{Name = "Select Local Player", IconMap = Explorer.LegacyClassIcons, Icon = 9, OnClick = function()
			pcall(function() if nodes[plr] then selection:Set(nodes[plr]) Explorer.ViewNode(nodes[plr]) end end)
		end})

		context:Register("SELECT_ALL_CHARACTERS",{Name = "Select All Characters", IconMap = Explorer.LegacyClassIcons, Icon = 2, OnClick = function()
			local newSelection = {}
			local sList = selection.List

			for i,v in next, service.Players:GetPlayers() do
				if v.Character and nodes[v.Character] then
					if i == 1 then Explorer.MakeNodeVisible(v.Character) end
					table.insert(newSelection, nodes[v.Character])
				end
			end

			selection:SetTable(newSelection)
			if #newSelection > 0 then
				Explorer.ViewNode(newSelection[1])
			else
				Explorer.Refresh()
			end
		end})

		context:Register("REFRESH_NIL",{Name = "Refresh Nil Instances", OnClick = function()
			Explorer.RefreshNilInstances()
		end})

		context:Register("HIDE_NIL",{Name = "Hide Nil Instances", OnClick = function()
			Explorer.HideNilInstances()
		end})

		Explorer.RightClickContext = context
	end

	Explorer.HideNilInstances = function()
		table.clear(nilMap)

		local disconnectCon = Instance.new("Folder").ChildAdded:Connect(function() end).Disconnect
		for i,v in next,nilCons do
			disconnectCon(v[1])
			disconnectCon(v[2])
		end
		table.clear(nilCons)

		for i = 1,#nilNode do
			coroutine.wrap(removeObject)(nilNode[i].Obj)
		end

		Explorer.Update()
		Explorer.Refresh()
	end

	Explorer.RefreshNilInstances = function()
		if not env.getnilinstances then return end

		local nilInsts = env.getnilinstances()
		local game = game
		local getDescs = game.GetDescendants
		--local newNilMap = {}
		--local newNilRoots = {}
		--local nilRoots = Explorer.NilRoots
		--local connect = game.DescendantAdded.Connect
		--local disconnect
		--if not nilRoots then nilRoots = {} Explorer.NilRoots = nilRoots end

		for i = 1,#nilInsts do
			local obj = nilInsts[i]
			if obj ~= game then
				nilMap[obj] = true
				--newNilRoots[obj] = true

				local descs = getDescs(obj)
				for j = 1,#descs do
					nilMap[descs[j]] = true
				end
			end
		end

		-- Remove unmapped nil nodes
		--[[for i = 1,#nilNode do
			local node = nilNode[i]
			if not newNilMap[node.Obj] then
				nilMap[node.Obj] = nil
				coroutine.wrap(removeObject)(node)
			end
		end]]

		--nilMap = newNilMap

		for i = 1,#nilInsts do
			local obj = nilInsts[i]
			local node = nodes[obj]
			if not node then coroutine.wrap(addObject)(obj) end
		end

		--[[
		-- Remove old root connections
		for obj in next,nilRoots do
			if not newNilRoots[obj] then
				if not disconnect then disconnect = obj[1].Disconnect end
				disconnect(obj[1])
				disconnect(obj[2])
			end
		end
		
		for obj in next,newNilRoots do
			if not nilRoots[obj] then
				nilRoots[obj] = {
					connect(obj.DescendantAdded,addObject),
					connect(obj.DescendantRemoving,removeObject)
				}
			end
		end]]

		--nilMap = newNilMap
		--Explorer.NilRoots = newNilRoots

		Explorer.Update()
		Explorer.Refresh()
	end

	Explorer.GetInstancePath = function(obj)
		local ffc = game.FindFirstChild
		local getCh = game.GetChildren
		local path = ""
		local curObj = obj
		local ts = tostring
		local match = string.match
		local gsub = string.gsub
		local tableFind = table.find
		local useGetCh = Settings.Explorer.CopyPathUseGetChildren
		local formatLuaString = Lib.FormatLuaString

		while curObj do
			if curObj == game then
				path = "game"..path
				break
			end

			local className = curObj.ClassName
			local curName = ts(curObj)
			local indexName
			if match(curName,"^[%a_][%w_]*$") then
				indexName = "."..curName
			else
				local cleanName = formatLuaString(curName)
				indexName = '["'..cleanName..'"]'
			end

			local parObj = curObj.Parent
			if parObj then
				local fc = ffc(parObj,curName)
				if useGetCh and fc and fc ~= curObj then
					local parCh = getCh(parObj)
					local fcInd = tableFind(parCh,curObj)
					indexName = ":GetChildren()["..fcInd.."]"
				elseif parObj == game and API.Classes[className] and API.Classes[className].Tags.Service then
					indexName = ':GetService("'..className..'")'
				end
			elseif parObj == nil then
				local getnil = "local getNil = function(name, class) for _, v in next, getnilinstances() do if v.ClassName == class and v.Name == name then return v end end end"
				local gotnil = "\n\ngetNil(\"%s\", \"%s\")"
				indexName = getnil .. gotnil:format(curObj.Name, className)
			end

			path = indexName..path
			curObj = parObj
		end

		return path
	end

	Explorer.DefaultProps = {
		["BasePart"] = {
			Position = function(Obj)
				local Player = service.Players.LocalPlayer
				if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
					Obj.Position = (Player.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, -10)).p
				end
				return Obj.Position
			end,
			Anchored = true
		},
		["GuiObject"] = {
			Position = function(Obj) return (Obj.Parent:IsA("ScreenGui") and UDim2.new(0.5, 0, 0.5, 0)) or Obj.Position end,
			Active = true
		}
	}

	Explorer.InitInsertObject = function()
		local context = Lib.ContextMenu.new()
		context.SearchEnabled = true
		context.MaxHeight = 400
		context:ApplyTheme({
			ContentColor = Settings.Theme.Main2,
			OutlineColor = Settings.Theme.Outline1,
			DividerColor = Settings.Theme.Outline1,
			TextColor = Settings.Theme.Text,
			HighlightColor = Settings.Theme.ButtonHover
		})

		local classes = {}
		for i,class in next,API.Classes do
			local tags = class.Tags
			if not tags.NotCreatable and not tags.Service then
				local rmdEntry = RMD.Classes[class.Name]
				classes[#classes+1] = {class,rmdEntry and rmdEntry.ClassCategory or "Uncategorized"}
			end
		end
		table.sort(classes,function(a,b)
			if a[2] ~= b[2] then
				return a[2] < b[2]
			else
				return a[1].Name < b[1].Name
			end
		end)

		local function defaultProps(obj)
			for class, props in pairs(Explorer.DefaultProps) do
				if obj:IsA(class) then
					for prop, value in pairs(props) do
						obj[prop] = (type(value) == "function" and value(obj)) or value
					end
				end
			end
		end

		local function onClick(className)
			local sList = selection.List
			local instNew = Instance.new
			for i = 1,#sList do
				local node = sList[i]
				local obj = node.Obj
				Explorer.MakeNodeVisible(node, true)
				local success, obj = pcall(instNew, className, obj)
				if success and obj then defaultProps(obj) end
			end
		end

		local lastCategory = ""
		for i = 1,#classes do
			local class = classes[i][1]
			local rmdEntry = RMD.Classes[class.Name]
			local iconInd = rmdEntry and tonumber(rmdEntry.ExplorerImageIndex) or 0
			local category = classes[i][2]

			if lastCategory ~= category then
				context:AddDivider(category)
				lastCategory = category
			end
			
			local icon
			if iconData then
				icon = iconData.Icons[class.Name] or iconData.Icons.Placeholder
			else
				icon = iconInd
			end
			context:Add({Name = class.Name, IconMap = Explorer.ClassIcons, Icon = icon, OnClick = onClick})
		end

		Explorer.InsertObjectContext = context
	end
	
	--[[
		Headers, Setups, Predicate, ObjectDefs
	]]
	Explorer.SearchFilters = { -- TODO: Use data table (so we can disable some if funcs don't exist)
		Comparison = {
			["isa"] = function(argString)
				local lower = string.lower
				local find = string.find
				local classQuery = string.split(argString)[1]
				if not classQuery then return end
				classQuery = lower(classQuery)

				local className
				for class,_ in pairs(API.Classes) do
					local cName = lower(class)
					if cName == classQuery then
						className = class
						break
					elseif find(cName,classQuery,1,true) then
						className = class
					end
				end
				if not className then return end

				return {
					Headers = {"local isa = game.IsA"},
					Predicate = "isa(obj,'"..className.."')"
				}
			end,
			["remotes"] = function(argString)
				return {
					Headers = {"local isa = game.IsA"},
					Predicate = "isa(obj,'RemoteEvent') or isa(obj,'RemoteFunction') or isa(obj,'UnreliableRemoteFunction')"
				}
			end,
			["bindables"] = function(argString)
				return {
					Headers = {"local isa = game.IsA"},
					Predicate = "isa(obj,'BindableEvent') or isa(obj,'BindableFunction')"
				}
			end,
			["rad"] = function(argString)
				local num = tonumber(argString)
				if not num then return end

				if not service.Players.LocalPlayer.Character or not service.Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") or not service.Players.LocalPlayer.Character.HumanoidRootPart:IsA("BasePart") then return end

				return {
					Headers = {"local isa = game.IsA", "local hrp = service.Players.LocalPlayer.Character.HumanoidRootPart"},
					Setups = {"local hrpPos = hrp.Position"},
					ObjectDefs = {"local isBasePart = isa(obj,'BasePart')"},
					Predicate = "(isBasePart and (obj.Position-hrpPos).Magnitude <= "..num..")"
				}
			end,
		},
		Specific = {
			["players"] = function()
				return function() return service.Players:GetPlayers() end
			end,
			["loadedmodules"] = function()
				return env.getloadedmodules
			end,
		},
		Default = function(argString,caseSensitive)
			local cleanString = argString:gsub("\"","\\\""):gsub("\n","\\n")
			if caseSensitive then
				return {
					Headers = {"local find = string.find"},
					ObjectDefs = {"local objName = tostring(obj)"},
					Predicate = "find(objName,\"" .. cleanString .. "\",1,true)"
				}
			else
				return {
					Headers = {"local lower = string.lower","local find = string.find","local tostring = tostring"},
					ObjectDefs = {"local lowerName = lower(tostring(obj))"},
					Predicate = "find(lowerName,\"" .. cleanString:lower() .. "\",1,true)"
				}
			end
		end,
		SpecificDefault = function(n)
			return {
				Headers = {},
				ObjectDefs = {"local isSpec"..n.." = specResults["..n.."][node]"},
				Predicate = "isSpec"..n
			}
		end,
	}

	Explorer.BuildSearchFunc = function(query)
		local specFilterList,specMap = {},{}
		local finalPredicate = ""
		local rep = string.rep
		local formatQuery = query:gsub("\\.","  "):gsub('".-"',function(str) return rep(" ",#str) end)
		local headers = {}
		local objectDefs = {}
		local setups = {}
		local find = string.find
		local sub = string.sub
		local lower = string.lower
		local match = string.match
		local ops = {
			["("] = "(",
			[")"] = ")",
			["||"] = " or ",
			["&&"] = " and "
		}
		local filterCount = 0
		local compFilters = Explorer.SearchFilters.Comparison
		local specFilters = Explorer.SearchFilters.Specific
		local init = 1
		local lastOp = nil

		local function processFilter(dat)
			if dat.Headers then
				local t = dat.Headers
				for i = 1,#t do
					headers[t[i]] = true
				end
			end

			if dat.ObjectDefs then
				local t = dat.ObjectDefs
				for i = 1,#t do
					objectDefs[t[i]] = true
				end
			end

			if dat.Setups then
				local t = dat.Setups
				for i = 1,#t do
					setups[t[i]] = true
				end
			end

			finalPredicate = finalPredicate..dat.Predicate
		end

		local found = {}
		local foundData = {}
		local find = string.find
		local sub = string.sub

		local function findAll(str,pattern)
			local count = #found+1
			local init = 1
			local sz = #pattern
			local x,y,extra = find(str,pattern,init,true)
			while x do
				found[count] = x
				foundData[x] = {sz,pattern}

				count = count+1
				init = y+1
				x,y,extra = find(str,pattern,init,true)
			end
		end
		local start = tick()
		findAll(formatQuery,'&&')
		findAll(formatQuery,"||")
		findAll(formatQuery,"(")
		findAll(formatQuery,")")
		table.sort(found)
		table.insert(found,#formatQuery+1)

		local function inQuotes(str)
			local len = #str
			if sub(str,1,1) == '"' and sub(str,len,len) == '"' then
				return sub(str,2,len-1)
			end
		end

		for i = 1,#found do
			local nextInd = found[i]
			local nextData = foundData[nextInd] or {1}
			local op = ops[nextData[2]]
			local term = sub(query,init,nextInd-1)
			term = match(term,"^%s*(.-)%s*$") or "" -- Trim

			if #term > 0 then
				if sub(term,1,1) == "!" then
					term = sub(term,2)
					finalPredicate = finalPredicate.."not "
				end

				local qTerm = inQuotes(term)
				if qTerm then
					processFilter(Explorer.SearchFilters.Default(qTerm,true))
				else
					local x,y = find(term,"%S+")
					if x then
						local first = sub(term,x,y)
						local specifier = sub(first,1,1) == "/" and lower(sub(first,2))
						local compFunc = specifier and compFilters[specifier]
						local specFunc = specifier and specFilters[specifier]

						if compFunc then
							local argStr = sub(term,y+2)
							local ret = compFunc(inQuotes(argStr) or argStr)
							if ret then
								processFilter(ret)
							else
								finalPredicate = finalPredicate.."false"
							end
						elseif specFunc then
							local argStr = sub(term,y+2)
							local ret = specFunc(inQuotes(argStr) or argStr)
							if ret then
								if not specMap[term] then
									specFilterList[#specFilterList + 1] = ret
									specMap[term] = #specFilterList
								end
								processFilter(Explorer.SearchFilters.SpecificDefault(specMap[term]))
							else
								finalPredicate = finalPredicate.."false"
							end
						else
							processFilter(Explorer.SearchFilters.Default(term))
						end
					end
				end				
			end

			if op then
				finalPredicate = finalPredicate..op
				if op == "(" and (#term > 0 or lastOp == ")") then -- Handle bracket glitch
					return
				else
					lastOp = op
				end
			end
			init = nextInd+nextData[1]
		end

		local finalSetups = ""
		local finalHeaders = ""
		local finalObjectDefs = ""

		for setup,_ in next,setups do finalSetups = finalSetups..setup.."\n" end
		for header,_ in next,headers do finalHeaders = finalHeaders..header.."\n" end
		for oDef,_ in next,objectDefs do finalObjectDefs = finalObjectDefs..oDef.."\n" end

		local template = [==[
local searchResults = searchResults
local nodes = nodes
local expandTable = Explorer.SearchExpanded
local specResults = specResults
local service = service

%s
local function search(root)	
%s
	
	local expandedpar = false
	for i = 1,#root do
		local node = root[i]
		local obj = node.Obj
		
%s
		
		if %s then
			expandTable[node] = 0
			searchResults[node] = true
			if not expandedpar then
				local parnode = node.Parent
				while parnode and (not searchResults[parnode] or expandTable[parnode] == 0) do
					expandTable[parnode] = true
					searchResults[parnode] = true
					parnode = parnode.Parent
				end
				expandedpar = true
			end
		end
		
		if #node > 0 then search(node) end
	end
end
return search]==]

		local funcStr = template:format(finalHeaders,finalSetups,finalObjectDefs,finalPredicate)
		local s,func = pcall(loadstring,funcStr)
		if not s or not func then return nil,specFilterList end

		local env = setmetatable({["searchResults"] = searchResults, ["nodes"] = nodes, ["Explorer"] = Explorer, ["specResults"] = specResults,
			["service"] = service},{__index = getfenv()})
		setfenv(func,env)

		return func(),specFilterList
	end

	Explorer.DoSearch = function(query)
		table.clear(Explorer.SearchExpanded)
		table.clear(searchResults)
		expanded = (#query == 0 and Explorer.Expanded or Explorer.SearchExpanded)
		searchFunc = nil

		if #query > 0 then	
			local expandTable = Explorer.SearchExpanded
			local specFilters

			local lower = string.lower
			local find = string.find
			local tostring = tostring

			local lowerQuery = lower(query)

			local function defaultSearch(root)
				local expandedpar = false
				for i = 1,#root do
					local node = root[i]
					local obj = node.Obj

					if find(lower(tostring(obj)),lowerQuery,1,true) then
						expandTable[node] = 0
						searchResults[node] = true
						if not expandedpar then
							local parnode = node.Parent
							while parnode and (not searchResults[parnode] or expandTable[parnode] == 0) do
								expanded[parnode] = true
								searchResults[parnode] = true
								parnode = parnode.Parent
							end
							expandedpar = true
						end
					end

					if #node > 0 then defaultSearch(node) end
				end
			end

			if Main.Elevated then
				local start = tick()
				searchFunc,specFilters = Explorer.BuildSearchFunc(query)
				--print("BUILD SEARCH",tick()-start)
			else
				searchFunc = defaultSearch
			end

			if specFilters then
				table.clear(specResults)
				for i = 1,#specFilters do -- Specific search filers that returns list of matches
					local resMap = {}
					specResults[i] = resMap
					local objs = specFilters[i]()
					for c = 1,#objs do
						local node = nodes[objs[c]]
						if node then
							resMap[node] = true
						end
					end
				end
			end

			if searchFunc then
				local start = tick()
				searchFunc(nodes[game])
				searchFunc(nilNode)
				--warn(tick()-start)
			end
		end

		Explorer.ForceUpdate()
	end

	Explorer.ClearSearch = function()
		Explorer.GuiElems.SearchBar.Text = ""
		expanded = Explorer.Expanded
		searchFunc = nil
	end

	Explorer.InitSearch = function()
		local searchBox = Explorer.GuiElems.ToolBar.SearchFrame.SearchBox
		Explorer.GuiElems.SearchBar = searchBox

		Lib.ViewportTextBox.convert(searchBox)

		searchBox.FocusLost:Connect(function()
			Explorer.DoSearch(searchBox.Text)
		end)
	end

	Explorer.InitEntryTemplate = function()
		entryTemplate = create({
			{1,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=1,BorderColor3=Color3.new(0,0,0),Font=3,Name="Entry",Position=UDim2.new(0,1,0,1),Size=UDim2.new(0,250,0,Explorer.RowHeight),Text="",TextSize=14,}},
			{2,"Frame",{BackgroundColor3=Color3.new(0.04313725605607,0.35294118523598,0.68627452850342),BackgroundTransparency=1,BorderColor3=Color3.new(0.33725491166115,0.49019610881805,0.73725491762161),BorderSizePixel=0,Name="Indent",Parent={1},Position=UDim2.new(0,20,0,0),Size=UDim2.new(1,-20,1,0),}},
			{3,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="EntryName",Parent={2},Position=UDim2.new(0,26,0,0),Size=UDim2.new(1,-26,1,0),Text="Workspace",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
			{4,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,ClipsDescendants=true,Font=3,Name="Expand",Parent={2},Position=UDim2.new(0,-20,0,0),Size=UDim2.new(0,20,0,Explorer.RowHeight),Text="",TextSize=14,}},
			{5,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://5642383285",ImageRectOffset=Vector2.new(144,16),ImageRectSize=Vector2.new(16,16),Name="Icon",Parent={4},Position=UDim2.new(0,2,0,math.floor((Explorer.RowHeight-16)/2)),ScaleType=4,Size=UDim2.new(0,16,0,16),}},
			{6,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,ImageRectOffset=Vector2.new(304,0),ImageRectSize=Vector2.new(16,16),Name="Icon",Parent={2},Position=UDim2.new(0,4,0,math.floor((Explorer.RowHeight-16)/2)),ScaleType=4,Size=UDim2.new(0,16,0,16),}},
		})

		local sys = Lib.ClickSystem.new()
		sys.AllowedButtons = {1,2}
		sys.TouchAccept=function(item,pos) return not Explorer.Dragging and not Lib.TouchGesture.inside(item.Indent.Expand,pos) end
		sys.TouchIdentity=function(item) local i=table.find(listEntries,item); return i and tree[i+Explorer.Index] end
		sys.TouchDragStart=function(item,input,node,dx,dy)
			local i=table.find(listEntries,item)
			if not i or not node or tree[i+Explorer.Index]~=node or Explorer.Dragging then return nil end
			if not selection.Map[node] then selection:Set(node); selection.Piviot=node; Explorer.Refresh() end
			return Explorer.StartDrag(input.Position.X-dx-treeFrame.AbsolutePosition.X,input.Position.Y-dy-treeFrame.AbsolutePosition.Y,input)
		end
		sys.TouchPanStart=function() return {x=scrollH.Index,y=scrollV.Index} end
		sys.TouchPan=function(dx,dy,start)
			if not start or Explorer.Dragging then return end
			scrollV:ScrollTo(start.y-math.round(dy/Explorer.RowHeight))
			scrollH:ScrollTo(start.x-math.round(dx))
		end
		sys.OnDown:Connect(function(item,combo,button)
			local ind = table.find(listEntries,item)
			if not ind then return end
			local node = tree[ind + Explorer.Index]
			if not node then return end

			local entry = listEntries[ind]

			if button == 1 then
				if combo == 2 then
					if node.Obj:IsA("LuaSourceContainer") then
						ScriptViewer.ViewScript(node.Obj)
					elseif #node > 0 and expanded[node] ~= 0 then
						expanded[node] = not expanded[node]
						Explorer.Update()
					end
				end

				if Properties.SelectObject(node.Obj) then
					sys.IsRenaming = false
					return
				end

				sys.IsRenaming = selection.Map[node]

				if Lib.IsShiftDown() then
					if not selection.Piviot then return end

					local fromIndex = table.find(tree,selection.Piviot)
					local toIndex = table.find(tree,node)
					if not fromIndex or not toIndex then return end
					fromIndex,toIndex = math.min(fromIndex,toIndex),math.max(fromIndex,toIndex)

					local sList = selection.List
					for i = #sList,1,-1 do
						local elem = sList[i]
						if selection.ShiftSet[elem] then
							selection.Map[elem] = nil
							table.remove(sList,i)
						end
					end
					selection.ShiftSet = {}
					for i = fromIndex,toIndex do
						local elem = tree[i]
						if not selection.Map[elem] then
							selection.ShiftSet[elem] = true
							selection.Map[elem] = true
							sList[#sList+1] = elem
						end
					end
					selection.Changed:Fire()
				elseif Lib.IsCtrlDown() then
					selection.ShiftSet = {}
					if selection.Map[node] then selection:Remove(node) else selection:Add(node) end
					selection.Piviot = node
					sys.IsRenaming = false
				elseif not selection.Map[node] then
					selection.ShiftSet = {}
					selection:Set(node)
					selection.Piviot = node
				end
			elseif button == 2 then
				if Properties.SelectObject(node.Obj) then
					return
				end

				if not Lib.IsCtrlDown() and not selection.Map[node] then
					selection.ShiftSet = {}
					selection:Set(node)
					selection.Piviot = node
					Explorer.Refresh()
				end
			end

			Explorer.Refresh()
		end)

		sys.OnRelease:Connect(function(item,combo,button,position)
			local ind = table.find(listEntries,item)
			if not ind then return end
			local node = tree[ind + Explorer.Index]
			if not node then return end

			if button == 1 then
				if selection.Map[node] and not Lib.IsShiftDown() and not Lib.IsCtrlDown() then
					selection.ShiftSet = {}
					selection:Set(node)
					selection.Piviot = node
					Explorer.Refresh()
				end

				if position then return end -- completed touch tap
				local id = sys.ClickId
				Lib.FastWait(sys.ComboTime)
				if combo == 1 and id == sys.ClickId and sys.IsRenaming and selection.Map[node] then
					Explorer.SetRenamingNode(node)
				end
			elseif button == 2 then
				Explorer.ShowRightClick(position)
			end
		end)
		Explorer.ClickSystem = sys
	end

	Explorer.InitDelCleaner = function()
		coroutine.wrap(function()
			local fw = Lib.FastWait
			while true do
				local processed = false
				local c = 0
				for _,node in next,nodes do
					if node.HasDel then
						local delInd
						for i = 1,#node do
							if node[i].Del then
								delInd = i
								break
							end
						end
						if delInd then
							for i = delInd+1,#node do
								local cn = node[i]
								if not cn.Del then
									node[delInd] = cn
									delInd = delInd+1
								end
							end
							for i = delInd,#node do
								node[i] = nil
							end
						end
						node.HasDel = false
						processed = true
						fw()
					end
					c = c + 1
					if c > 10000 then
						c = 0
						fw()
					end
				end
				if processed and not refreshDebounce then Explorer.PerformRefresh() end
				fw(0.5)
			end
		end)()
	end

	Explorer.UpdateSelectionVisuals = function()
		local holder = Explorer.SelectionVisualsHolder
		local isa = game.IsA
		local clone = game.Clone
		if not holder then
			holder = Instance.new("ScreenGui")
			holder.Name = "ExplorerSelections"
			holder.DisplayOrder = Main.DisplayOrders.Core
			Lib.ShowGui(holder)
			Explorer.SelectionVisualsHolder = holder
			Explorer.SelectionVisualCons = {}

			local guiTemplate = create({
				{1,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Size=UDim2.new(0,100,0,100),}},
				{2,"Frame",{BackgroundColor3=Color3.new(0.04313725605607,0.35294118523598,0.68627452850342),BorderSizePixel=0,Parent={1},Position=UDim2.new(0,-1,0,-1),Size=UDim2.new(1,2,0,1),}},
				{3,"Frame",{BackgroundColor3=Color3.new(0.04313725605607,0.35294118523598,0.68627452850342),BorderSizePixel=0,Parent={1},Position=UDim2.new(0,-1,1,0),Size=UDim2.new(1,2,0,1),}},
				{4,"Frame",{BackgroundColor3=Color3.new(0.04313725605607,0.35294118523598,0.68627452850342),BorderSizePixel=0,Parent={1},Position=UDim2.new(0,-1,0,0),Size=UDim2.new(0,1,1,0),}},
				{5,"Frame",{BackgroundColor3=Color3.new(0.04313725605607,0.35294118523598,0.68627452850342),BorderSizePixel=0,Parent={1},Position=UDim2.new(1,0,0,0),Size=UDim2.new(0,1,1,0),}},
			})
			Explorer.SelectionVisualGui = guiTemplate

			local boxTemplate = Instance.new("SelectionBox")
			boxTemplate.LineThickness = 0.03
			boxTemplate.Color3 = Color3.fromRGB(0, 170, 255)
			Explorer.SelectionVisualBox = boxTemplate
		end
		holder:ClearAllChildren()

		-- Updates theme
		for i,v in pairs(Explorer.SelectionVisualGui:GetChildren()) do
			v.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
		end

		local attachCons = Explorer.SelectionVisualCons
		for i = 1,#attachCons do
			attachCons[i].Destroy()
		end
		table.clear(attachCons)

		local partEnabled = Settings.Explorer.PartSelectionBox
		local guiEnabled = Settings.Explorer.GuiSelectionBox
		if not partEnabled and not guiEnabled then return end

		local svg = Explorer.SelectionVisualGui
		local svb = Explorer.SelectionVisualBox
		local attachTo = Lib.AttachTo
		local sList = selection.List
		local count = 1
		local boxCount = 0
		local workspaceNode = nodes[workspace]
		for i = 1,#sList do
			if boxCount > 1000 then break end
			local node = sList[i]
			local obj = node.Obj

			if node ~= workspaceNode then
				if isa(obj,"GuiObject") and guiEnabled then
					local newVisual = clone(svg)
					attachCons[count] = attachTo(newVisual,{Target = obj, Resize = true})
					count = count + 1
					newVisual.Parent = holder
					boxCount = boxCount + 1
				elseif isa(obj,"PVInstance") and partEnabled then
					local newBox = clone(svb)
					newBox.Adornee = obj
					newBox.Parent = holder
					boxCount = boxCount + 1
				end
			end
		end
	end

	Explorer.Init = function()
		Explorer.LegacyClassIcons = Lib.IconMap.newLinear("rbxasset://textures/ClassImages.PNG", 16,16)
		
		if Settings.ClassIcon ~= nil and Settings.ClassIcon ~= "Old" then
			iconData = Lib.IconMap.getIconDataFromName(Settings.ClassIcon)
			
			Explorer.ClassIcons = Lib.IconMap.new("rbxassetid://"..tostring(iconData.MapId), iconData.IconSize * iconData.Witdh, iconData.IconSize * iconData.Height,iconData.IconSize,iconData.IconSize)
			-- move every value dict 1 behind because SetDict starts at 0 not 1 lol
			local fixed = {}
			for i,v in pairs(iconData.Icons) do
				fixed[i] = v - 1
			end
			
			iconData.Icons = fixed
			Explorer.ClassIcons:SetDict(fixed)
		else
			Explorer.ClassIcons = Lib.IconMap.newLinear("rbxasset://textures/ClassImages.PNG", 16,16)
		end
		
		Explorer.MiscIcons = Main.MiscIcons

		clipboard = {}

		selection = Lib.Set.new()
		selection.ShiftSet = {}
		selection.Changed:Connect(Properties.ShowExplorerProps)
		Explorer.Selection = selection

		Explorer.InitRightClick()
		Explorer.InitInsertObject()
		Explorer.SetSortingEnabled(Settings.Explorer.Sorting)
		Explorer.Expanded = setmetatable({},{__mode = "k"})
		Explorer.SearchExpanded = setmetatable({},{__mode = "k"})
		expanded = Explorer.Expanded

		nilNode.Obj.Name = "Nil Instances"
		nilNode.Locked = true

		local explorerItems = create({
			{1,"Folder",{Name="ExplorerItems",}},
			{2,"Frame",{BackgroundColor3=Color3.new(0.20392157137394,0.20392157137394,0.20392157137394),BorderSizePixel=0,Name="ToolBar",Parent={1},Size=UDim2.new(1,0,0,22),}},
			{3,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.1176470592618,0.1176470592618,0.1176470592618),BorderSizePixel=0,Name="SearchFrame",Parent={2},Position=UDim2.new(0,3,0,1),Size=UDim2.new(1,-6,0,18),}},
			{4,"TextBox",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,ClearTextOnFocus=false,Font=3,Name="SearchBox",Parent={3},PlaceholderColor3=Color3.new(0.39215689897537,0.39215689897537,0.39215689897537),PlaceholderText="Search workspace",Position=UDim2.new(0,4,0,0),Size=UDim2.new(1,-24,0,18),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,TextXAlignment=0,}},
			{5,"UICorner",{CornerRadius=UDim.new(0,2),Parent={3},}},
			{6,"UIStroke",{Thickness=1.4,Parent={3},Color=Color3.fromRGB(42,42,42)}},
			{7,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Reset",Parent={3},Position=UDim2.new(1,-17,0,1),Size=UDim2.new(0,16,0,16),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,}},
			{8,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://5034718129",ImageColor3=Color3.new(0.39215686917305,0.39215686917305,0.39215686917305),Parent={7},Size=UDim2.new(0,16,0,16),}},
			{9,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Refresh",Parent={2},Position=UDim2.new(1,-20,0,1),Size=UDim2.new(0,18,0,18),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,Visible=false,}},
			{10,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://5642310344",Parent={9},Position=UDim2.new(0,3,0,3),Size=UDim2.new(0,12,0,12),}},
			{11,"Frame",{BackgroundColor3=Color3.new(0.15686275064945,0.15686275064945,0.15686275064945),BorderSizePixel=0,Name="ScrollCorner",Parent={1},Position=UDim2.new(1,-16,1,-16),Size=UDim2.new(0,16,0,16),Visible=false,}},
			{12,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,ClipsDescendants=true,Name="List",Parent={1},Position=UDim2.new(0,0,0,23),Size=UDim2.new(1,0,1,-23),}}
		})

		toolBar = explorerItems.ToolBar
		treeFrame = explorerItems.List

		Explorer.GuiElems.ToolBar = toolBar
		Explorer.GuiElems.TreeFrame = treeFrame

		scrollV = Lib.ScrollBar.new()		
		scrollV.WheelIncrement = 3
		scrollV.Gui.Position = UDim2.new(1,-16,0,23)
		scrollV:SetScrollFrame(treeFrame)
		scrollV.Scrolled:Connect(function()
			Explorer.Index = scrollV.Index
			Explorer.Refresh()
		end)

		scrollH = Lib.ScrollBar.new(true)
		scrollH.Increment = 5
		scrollH.WheelIncrement = Explorer.EntryIndent
		scrollH.Gui.Position = UDim2.new(0,0,1,-16)
		scrollH.Scrolled:Connect(function()
			Explorer.Refresh()
		end)

		local window = Lib.Window.new()
		Explorer.Window = window
		window:SetTitle("Explorer")
		window.GuiElems.Line.Position = UDim2.new(0,0,0,22)

		Explorer.InitEntryTemplate()
		toolBar.Parent = window.GuiElems.Content
		treeFrame.Parent = window.GuiElems.Content
		explorerItems.ScrollCorner.Parent = window.GuiElems.Content
		scrollV.Gui.Parent = window.GuiElems.Content
		scrollH.Gui.Parent = window.GuiElems.Content

		-- Init stuff that requires the window
		Explorer.InitRenameBox()
		Explorer.InitSearch()
		Explorer.InitDelCleaner()
		selection.Changed:Connect(Explorer.UpdateSelectionVisuals)

		-- Window events
		window.GuiElems.Main:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if Explorer.Active then
				Explorer.UpdateView()
				Explorer.Refresh()
			end
		end)
		window.OnActivate:Connect(function()
			Explorer.Active = true
			Explorer.UpdateView()
			Explorer.Update()
			Explorer.Refresh()
		end)
		window.OnRestore:Connect(function()
			Explorer.Active = true
			Explorer.UpdateView()
			Explorer.Update()
			Explorer.Refresh()
		end)
		window.OnDeactivate:Connect(function() Explorer.Active = false end)
		window.OnMinimize:Connect(function() Explorer.Active = false end)

		-- Settings
		autoUpdateSearch = Settings.Explorer.AutoUpdateSearch

		-- Fill in nodes
		nodes[game] = {Obj = game}
		expanded[nodes[game]] = true

		-- Nil Instances
		if env.getnilinstances then
			nodes[nilNode.Obj] = nilNode
		end

		Explorer.SetupConnections()

		local insts = getDescendants(game)
		if Main.Elevated then
			for i = 1,#insts do
				local obj = insts[i]
				local par = nodes[ffa(obj,"Instance")]
				if not par then continue end
				local newNode = {
					Obj = obj,
					Parent = par,
				}
				nodes[obj] = newNode
				par[#par+1] = newNode
			end
		else
			for i = 1,#insts do
				local obj = insts[i]
				local s,parObj = pcall(ffa,obj,"Instance")
				local par = nodes[parObj]
				if not par then continue end
				local newNode = {
					Obj = obj,
					Parent = par,
				}
				nodes[obj] = newNode
				par[#par+1] = newNode
			end
		end
	end

	return Explorer
end

return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end,
["ScriptViewer"] = function()
--[[
	Script Viewer App Module
	
	A script viewer that is basically a notepad
]]
-- Common Locals
local Main,Lib,Apps,Settings -- Main Containers
local Explorer, Properties, ScriptViewer, Notebook -- Major Apps
local API,RMD,env,service,plr,create,createSimple -- Main Locals

local function initDeps(data)
	Main = data.Main
	Lib = data.Lib
	Apps = data.Apps
	Settings = data.Settings

	API = data.API
	RMD = data.RMD
	env = data.env
	service = data.service
	plr = data.plr
	create = data.create
	createSimple = data.createSimple
end

local function initAfterMain()
	Explorer = Apps.Explorer
	Properties = Apps.Properties
	ScriptViewer = Apps.ScriptViewer
	Notebook = Apps.Notebook
end

local executorName = "Unknown"
local executorVersion = "???"
if identifyexecutor then
	local name,ver = identifyexecutor()
	executorName = name
	executorVersion = ver
elseif game:GetService("RunService"):IsStudio() then
	executorName = "Studio"
	executorVersion = version()
end

local function getPath(obj)
	if obj.Parent == nil then
		return "Nil parented"
	else
		return Explorer.GetInstancePath(obj)
	end
end

local cachedAnalyzer
local function loadSIREAnalyzer()
local Tokenizer = (function()
-- Local, conservative identifier suggestions. No execution or networking.
local A = {}
local keywords = {}
for word in ('and break do else elseif end false for function if in local nil not or repeat return then true until while continue type export const'):gmatch('%S+') do keywords[word] = true end
local function longClose(s,i)
    local eq = s:match('^%[(=*)%[',i)
    if eq == nil then return nil end
    local _, finish = s:find(']'..eq..']',i+2+#eq,true)
    if not finish then error('Unterminated long literal or comment',0) end
    return finish
end
function A.lex(s,step,rawLimit)
    local t, i, line = {}, 1, 1
    local function push(kind,j)
        if step then step('Lex',i,#s) end
        local raw=s:sub(i,j)
        if rawLimit and #t>=rawLimit then error('Raw token budget exceeded',0) end
        t[#t+1]={kind=kind,value=raw,first=i,last=j,line=line}
        local _,n=raw:gsub('\n',''); line=line+n; i=j+1
    end
    while i<=#s do
        local c=s:sub(i,i)
        if c:match('%s') then if c=='\n' then line=line+1 end; i=i+1
        elseif s:sub(i,i+1)=='--' then
            local j=longClose(s,i+2) or ((s:find('\n',i+2,true) or (#s+1))-1)
            push('comment',j)
        elseif c=='"' or c=="'" or c=='`' then
            local j=i+1
            while j<=#s do
                local d=s:sub(j,j)
                if d=='\\' then j=j+2 elseif d==c then break else j=j+1 end
            end
            if j>#s then error('Unterminated string',0) end
            push(c=='`' and 'interpolation' or 'string',j)
        elseif c=='[' then local j=longClose(s,i); if j then push('string',j) else push('symbol',i) end
        elseif c:match('[%a_]') then
            local j=i+1; while s:sub(j,j):match('[%w_]') do j=j+1 end
            local v=s:sub(i,j-1); push(keywords[v] and v~='type' and v~='export' and v~='const' and 'keyword' or 'id',j-1)
        elseif c:match('%d') or (c=='.' and s:sub(i+1,i+1):match('%d')) then
            -- Base-specific scan: e/E in a hexadecimal integer is a digit, not an exponent.
            local j=i
            local function digits(pattern)
                local count=0
                while j<=#s do
                    local d=s:sub(j,j)
                    if d:match(pattern) then count=count+1; j=j+1
                    elseif d=='_' then j=j+1 else break end
                end
                return count
            end
            local prefix=s:sub(i,i+1):lower()
            if prefix=='0x' or prefix=='0b' then
                j=i+2
                if digits(prefix=='0x' and '[%da-fA-F]' or '[01]')==0 then error('Invalid base literal',0) end
            else
                local count=digits('%d')
                if s:sub(j,j)=='.' and s:sub(j,j+1)~='..' then j=j+1; count=count+digits('%d') end
                if count==0 then error('Invalid numeric literal',0) end
                if s:sub(j,j):match('[eE]') then
                    j=j+1; if s:sub(j,j):match('[+-]') then j=j+1 end
                    if digits('%d')==0 then error('Invalid decimal exponent',0) end
                end
            end
            if s:sub(j,j):match('[%w_]') then error('Invalid numeric suffix',0) end
            push('number',j-1)
        else push('symbol',i) end
    end
    return t
end

A.keywords=keywords
return A

end)()
local Rules = (function()
local function lowerFirst(s) return s:sub(1,1):lower()..s:sub(2) end
local function clean(s)
    s=s:gsub('[^%w_ ]',' '):gsub('%s+(%w)',function(c) return c:upper() end):gsub('%s','')
    if s=='' or not s:match('^[%a_]') then return nil end
    s=lowerFirst(s); if Tokenizer.keywords[s] then s=s..'Value' end
    return s
end
local function generic(v)
    return v:match('^[vualp]%d+$') or v:match('^[vualp]_[ualp]_%d+$') or v:match('^[vualp]_%d+$') or v:match('^var_?%d+$') or v:match('^arg_?%d+$') or v:match('^tmp_?%d+$') or v:match('^local_?%d+$')
end
local function literal(t)
    if t and t.kind=='string' then return t.value:match('^["\']([%w_ ]+)["\']$') end
end

return {clean=clean,generic=generic,literal=literal}

end)()
local Knowledge = (function()
-- Domain evidence, not a trained model. Values are names, not types or probabilities.
return {
    methods={GetTags='tags',GetTagged='taggedInstances',GetTextBoundsAsync='textBounds',GetMass='mass',GetConnectedParts='connectedParts',GetPartsInPart='overlappingParts',GetPartBoundsInBox='overlappingParts',GetPartBoundsInRadius='overlappingParts',GetServerTimeNow='serverTime',GetDebugId='debugId',WorldToViewportPoint='viewportPoint',GetVelocityAtPosition='velocity',GetChildren='children',GetDescendants='descendants',GetPlayers='players',GetAttributes='attributes',GetFullName='fullName',GetPivot='pivot',GetBoundingBox='boundingBox',GetMouse='mouse',GetCharacterAppearanceAsync='appearance',GetPropertyChangedSignal='propertyChangedSignal',GetAttributeChangedSignal='attributeChangedSignal',FindFirstAncestor='ancestor',FindFirstAncestorOfClass='ancestor',IsA='matchesClass',IsDescendantOf='isDescendant',Raycast='raycastResult',Clone='clone',Connect='connection',Wait='eventValue',GetState='state',GetValue='value',GetAttribute='attributeValue',Lerp='interpolatedValue',Dot='dotProduct',Cross='crossProduct'},
    constructors={Vector3='vector',Vector2='vector',CFrame='transform',Color3='color',UDim2='size',UDim='dimension',RaycastParams='raycastParams',OverlapParams='overlapParams',TweenInfo='tweenInfo',NumberSequence='numberSequence',ColorSequence='colorSequence',Random='randomGenerator',DateTime='dateTime'},
    members={UserId='player',Character='player',CharacterAdded='player',Health='humanoid',WalkSpeed='humanoid',JumpPower='humanoid',Position='part',Anchored='part',AssemblyLinearVelocity='part',Magnitude='vector',Unit='vector',MouseButton1Click='button',Activated='button',Text='textObject',TextColor3='textObject',PlaybackSpeed='sound',SoundId='sound',FieldOfView='camera',CameraSubject='camera',WorldPosition='attachment',Hit='mouse',Instance='raycastResult',Normal='raycastResult'},
    calls={tonumber='numberValue',tostring='textValue',typeof='typeName',type='typeName',pcall='success',xpcall='success'},
    libraries={math={sin='sine',cos='cosine',atan2='angle',rad='radians',deg='degrees',round='roundedValue',noise='noiseValue',abs='absoluteValue',floor='roundedDown',ceil='roundedUp',clamp='clampedValue',random='randomValue',sqrt='squareRoot',min='minimum',max='maximum'},string={match='matchedText',gsub='replacedText',find='matchIndex',rep='repeatedText',format='formattedText',lower='lowercaseText',upper='uppercaseText',sub='substring',len='textLength',split='segments'},table={unpack='unpackedValue',freeze='frozenTable',concat='joinedText',clone='copiedTable',create='items',find='index',pack='packedValues'},os={clock='startTime',time='timestamp'},task={spawn='thread',defer='thread',delay='thread'}},
}

end)()
local ScopeParser = (function()
-- Original source-only parser. Unsupported syntax fails closed.
local P={}
local precedence={['or']=1,['and']=2,['<']=3,['>']=3,['<=']=3,['>=']=3,['~=']=3,['==']=3,['..']=4,['+']=5,['-']=5,['*']=6,['/']=6,['//']=6,['%']=6,['^']=8}
local right={['..']=true,['^']=true}
local compound={['+=']=true,['-=']=true,['*=']=true,['/=']=true,['//=']=true,['%=']=true,['^=']=true,['..=']=true}
local stop={['end']=true,['else']=true,['elseif']=true,['until']=true}
function P.parse(source,tokenLimit,step)
    local raw=Tokenizer.lex(source,step,(tokenLimit or 24000)*3)
    local t,occupied={},{}
    local i=1
    while i<=#raw do
        if step then step('Normalize tokens',i,#raw) end
        local x=raw[i]
        if x.kind=='interpolation' then error('Interpolated strings require manual review',0) end
        if x.kind=='id' then occupied[x.value]=true end
        if x.kind~='comment' then
            if x.kind=='symbol' then
                for _,n in ipairs({3,2}) do
                    local y=raw[i+n-1]
                    if y and y.kind=='symbol' and y.last-x.first+1==n then
                        local op=source:sub(x.first,y.last)
                        if precedence[op] or compound[op] or op=='...' or op=='::' or op=='->' then
                            x={kind='symbol',value=op,first=x.first,last=y.last,line=x.line}; i=i+n-1; break
                        end
                    end
                end
            end
            t[#t+1]=x
        end
        i=i+1
    end
    if #t>(tokenLimit or 24000) then error('Token budget exceeded',0) end
    local pos,depth=1,0
    local bindings,refs,scopes,assignments,calls,members,functions,loops,returns={},{},{},{},{},{},{},{},{}
    local scope={names={},parent=nil,fn=0}; scopes[1]=scope
    local function enter(fn) local s={names={},parent=scope,fn=fn or scope.fn}; scopes[#scopes+1]=s; scope=s end
    local function leave() scope=scope.parent end
    local function v(offset) local x=t[pos+(offset or 0)]; return x and x.value or '<eof>' end
    local function fail(msg) error(msg..' near token '..pos..' (line '..(t[pos] and t[pos].line or 0)..')',0) end
    local function take() if step then step('Parse references',pos,#t) end; local x=t[pos]; if not x then fail('Unexpected end') end; pos=pos+1; return x end
    local function accept(s) if v()==s then return take() end end
    local function expect(s) if v()~=s then fail('Expected '..s) end; return take() end
    local function identifier() local x=t[pos]; if not x or (x.kind~='id' and x.value~='type') then fail('Expected identifier') end; return take() end
    local function pushDepth() depth=depth+1; if depth>100 then fail('Nesting budget exceeded') end end
    local function popDepth() depth=depth-1 end
    local function lookup(name) local s=scope; while s do if s.names[name] then return s.names[name] end; s=s.parent end end
    local function bind(tok,role)
        local b={id=#bindings+1,name=tok.value,token=tok,role=role,refs={tok},fn=scope.fn,writes=0,captured=false}; bindings[#bindings+1]=b; scope.names[b.name]=b; refs[tok.first]=b.id; return b
    end
    local function reference(tok)
        local b=lookup(tok.value); if b then b.refs[#b.refs+1]=tok; refs[tok.first]=b.id; if b.fn~=scope.fn then b.captured=true end end
        return {kind='ref',name=tok.value,binding=b,token=tok}
    end
    local expr,block,func,statement
    local typeExpr
    local function typeAtom()
        pushDepth()
        local x=t[pos]
        if v()=='typeof' then fail('typeof type expression requires manual review') end
        local name
        if accept('{') then
            while v()~='}' do
                if accept('[') then typeExpr(); expect(']'); expect(':'); typeExpr()
                elseif t[pos] and (t[pos].kind=='id' or t[pos].kind=='string') and v(1)==':' then take(); take(); typeExpr()
                else typeExpr() end
                if not (accept(',') or accept(';')) then break end
            end
            expect('}')
        elseif accept('(') then
            if v()~=')' then repeat typeExpr() until not accept(',') end
            expect(')'); if accept('->') then typeExpr() end
        elseif x and (x.kind=='id' or x.kind=='string' or v()=='nil' or v()=='true' or v()=='false') then
            local tok=take(); name=tok.value
            if v()=='.' then reference(tok) end
            while accept('.') do identifier(); name=nil end
            if accept('<') then repeat typeExpr() until not accept(','); expect('>'); name=nil end
        else fail('Unsupported type annotation') end
        if accept('?') then name=nil end
        popDepth(); return name
    end
    typeExpr=function()
        local name=typeAtom()
        while v()=='|' or v()=='&' do take(); typeAtom(); name=nil end
        return name
    end
    local function annotatedName()
        local tok=identifier(); local annotation
        if accept(':') then annotation=typeExpr() end
        return {token=tok,annotation=annotation}
    end
    local function list() local out={expr(1)}; while accept(',') do out[#out+1]=expr(1) end; return out end
    local function record(lhs,rhs,decl)
        for j,l in ipairs(lhs) do
            local r=rhs[j]; local tail=rhs[#rhs]; local expands=j>#rhs and tail and tail.kind=='call'; if l.kind=='ref' and l.binding then l.binding.writes=l.binding.writes+1 end
            assignments[#assignments+1]={left=l,right=r,decl=decl,slot=expands and (j-#rhs+1) or 1,pack=not not expands,first=tail,owner=scope.fn}
        end
    end
    local function args()
        if accept('(') then local a={}; if v()~=')' then a=list() end; expect(')'); return a end
        if v()=='{' or (t[pos] and t[pos].kind=='string') then return {expr(9)} end
        fail('Expected call arguments')
    end
    local function postfix(node)
        while true do
            if accept('.') then local name=identifier().value; node={kind='member',base=node,name=name}; members[#members+1]=node
            elseif accept('[') then local key=expr(1); expect(']'); node={kind='index',base=node,key=key}
            elseif accept(':') then local name=identifier().value; node={kind='call',base=node,method=name,args=args()}; calls[#calls+1]=node
            elseif v()=='(' or v()=='{' or (t[pos] and t[pos].kind=='string') then node={kind='call',base=node,args=args()}; calls[#calls+1]=node
            else break end
        end
        return node
    end
    func=function(method)
        pushDepth(); local f={kind='function',params={}}; functions[#functions+1]=f; f.id=#functions; enter(f.id)
        if method then scope.names.self={id=0,name='self',refs={},fn=scope.fn,writes=0} end
        expect('(')
        if v()~=')' then
            repeat if accept('...') then if accept(':') then typeExpr() end; break end; local n=annotatedName(); local b=bind(n.token,'parameter'); b.annotation=n.annotation; f.params[#f.params+1]=b until not accept(',')
        end
        expect(')'); if accept(':') then f.returnAnnotation=typeExpr() end; block(); expect('end'); leave(); popDepth(); return f
    end
    expr=function(min)
        pushDepth(); local node; local x=t[pos]; local s=v()
        if s=='not' or s=='-' or s=='#' then take(); node={kind='unary',op=s,arg=expr(7)}
        elseif s=='function' then take(); node=func(false)
        elseif s=='if' then
            take(); local choices={}; expr(1); expect('then'); choices[#choices+1]=expr(1)
            while accept('elseif') do expr(1); expect('then'); choices[#choices+1]=expr(1) end
            expect('else'); choices[#choices+1]=expr(1); node={kind='choice',choices=choices}
        elseif accept('{') then
            node={kind='table'}
            while v()~='}' do
                if accept('[') then expr(1); expect(']'); expect('='); expr(1)
                elseif t[pos] and t[pos].kind=='id' and v(1)=='=' then take(); take(); expr(1)
                else expr(1) end
                if not (accept(',') or accept(';')) then break end
            end; expect('}')
        elseif accept('(') then node={kind='group',arg=expr(1)}; expect(')'); node=postfix(node)
        elseif x and (x.kind=='number' or x.kind=='string' or s=='nil' or s=='true' or s=='false' or s=='...') then take(); node={kind='literal',token=x}
        elseif x and (x.kind=='id' or s=='type') then node=postfix(reference(identifier()))
        else fail('Unsupported expression') end
        while precedence[v()] and precedence[v()]>=min do local op=take().value; local p=precedence[op]; node={kind='binary',op=op,left=node,right=expr(right[op] and p or p+1)} end
        popDepth(); return node
    end
    statement=function()
        local s=v()
        if accept(';') then return
        elseif accept('local') then
            if accept('function') then local b=bind(identifier(),'function'); local f=func(false); record({{kind='ref',binding=b}},{f},true)
            else
                local names={annotatedName()}; while accept(',') do names[#names+1]=annotatedName() end
                local rhs={}; if accept('=') then rhs=list() end
                local lhs={}; for _,n in ipairs(names) do local b=bind(n.token,'local'); b.annotation=n.annotation; lhs[#lhs+1]={kind='ref',binding=b} end; record(lhs,rhs,true)
            end
        elseif accept('function') then
            local target=reference(identifier()); local method=false
            while accept('.') do target={kind='member',base=target,name=identifier().value} end
            if accept(':') then method=true; target={kind='member',base=target,name=identifier().value} end
            record({target},{func(method)},false)
        elseif accept('if') then
            expr(1); expect('then'); enter(); block(); leave()
            while accept('elseif') do expr(1); expect('then'); enter(); block(); leave() end
            if accept('else') then enter(); block(); leave() end; expect('end')
        elseif accept('while') then expr(1); expect('do'); enter(); block(); leave(); expect('end')
        elseif accept('repeat') then enter(); block(); expect('until'); expr(1); leave()
        elseif accept('do') then enter(); block(); leave(); expect('end')
        elseif accept('for') then
            local names={identifier()}; local mode,values
            if accept('=') then mode='numeric'; values=list(); if #values<2 or #values>3 then fail('Invalid numeric loop') end
            else mode='generic'; while accept(',') do names[#names+1]=identifier() end; expect('in'); values=list() end
            expect('do'); enter(); local bs={}; for _,tok in ipairs(names) do bs[#bs+1]=bind(tok,'loop') end; loops[#loops+1]={mode=mode,values=values,bindings=bs}; block(); leave(); expect('end')
        elseif accept('return') then local values={}; if v()~='<eof>' and not stop[v()] and v()~=';' then values=list() end; returns[#returns+1]={owner=scope.fn,values=values}; accept(';')
        elseif accept('break') or accept('continue') then return
        else
            local first=expr(1); local lhs={first}; while accept(',') do lhs[#lhs+1]=expr(1) end
            if accept('=') then for _,l in ipairs(lhs) do if l.kind~='ref' and l.kind~='member' and l.kind~='index' then fail('Invalid assignment target') end end; record(lhs,list(),false)
            elseif compound[v()] then local op=take().value; if #lhs~=1 or (first.kind~='ref' and first.kind~='member' and first.kind~='index') then fail('Invalid compound assignment') end; record(lhs,{{kind='binary',op=op:sub(1,-2),left=first,right=expr(1)}},false)
            elseif #lhs~=1 or first.kind~='call' then fail('Unsupported statement '..s) end
        end
    end
    block=function() pushDepth(); while v()~='<eof>' and not stop[v()] do statement() end; popDepth() end
    block(); if pos<=#t then fail('Unexpected block terminator') end
    return {source=source,tokens=t,bindings=bindings,refs=refs,occupied=occupied,assignments=assignments,calls=calls,members=members,functions=functions,loops=loops,scopes=scopes,returns=returns}
end
return P

end)()
local Roles = (function()
-- Original naming hints. Hints describe syntax, not proven runtime types.
return {
    events={Heartbeat={'deltaTime'},RenderStepped={'deltaTime'},Stepped={'time','deltaTime'},PreSimulation={'deltaTime'},PostSimulation={'deltaTime'},InputBegan={'input','gameProcessed'},InputEnded={'input','gameProcessed'},InputChanged={'input','gameProcessed'},ChildAdded={'child'},ChildRemoved={'child'},DescendantAdded={'descendant'},DescendantRemoving={'descendant'},CharacterAdded={'character'},CharacterRemoving={'character'},PlayerAdded={'player'},PlayerRemoving={'player'},Touched={'otherPart'},TouchEnded={'otherPart'}},
    arguments={
        ['math.clamp']={'value','minimum','maximum'},['math.rad']={'degrees'},['math.deg']={'radians'},['math.floor']={'value'},['math.sqrt']={'value'},['table.insert']={'items','item'},['table.remove']={'items','index'},['table.find']={'items','item'},['string.sub']={'text','startIndex','endIndex'},['string.find']={'text','pattern','startIndex'},['string.gsub']={'text','pattern','replacement'},['string.split']={'text','separator'},['task.wait']={'duration'},['Vector3.new']={'x','y','z'},['Vector2.new']={'x','y'},['Color3.fromRGB']={'red','green','blue'},['buffer.create']={'size'},['buffer.len']={'dataBuffer'},['buffer.readu8']={'dataBuffer','offset'},['buffer.readu16']={'dataBuffer','offset'},['buffer.readu32']={'dataBuffer','offset'},['buffer.writeu8']={'dataBuffer','offset','value'},['buffer.writeu16']={'dataBuffer','offset','value'},['buffer.writeu32']={'dataBuffer','offset','value'},
    },
    methodArguments={WaitForChild={'childName','timeout'},FindFirstChild={'childName','recursive'},SetAttribute={'attributeName','attributeValue'},GetAttribute={'attributeName'},TakeDamage={'damage'},MoveTo={'destination'},PivotTo={'transform'},GetPropertyChangedSignal={'propertyName'},GetAttributeChangedSignal={'attributeName'},Raycast={'origin','direction','raycastParams'},Lerp={'target','alpha'},IsA={'className'}},
    resultPacks={pcall={'success','result'},xpcall={'success','result'},['string.find']={'startIndex','endIndex'},['string.gsub']={'replacedText','replacementCount'},['math.modf']={'integerPart','fractionalPart'},WorldToViewportPoint={'viewportPoint','onScreen'},GetBoundingBox={'boundingTransform','boundingSize'}},
    memberValues={Health='health',MaxHealth='maxHealth',WalkSpeed='walkSpeed',JumpPower='jumpPower',Position='position',Size='size',CFrame='transform',Transparency='transparency',Text='text',Visible='visible',Enabled='enabled',Color='color',Name='name',Parent='parent',Volume='volume',FieldOfView='fieldOfView',AssemblyLinearVelocity='velocity',Magnitude='magnitude',UserId='userId',Value='value'},
    constructors={['Color3.fromRGB']='color',['Color3.fromHSV']='color',['CFrame.Angles']='rotation',['CFrame.lookAt']='transform',['Vector3.zero']='vector',['Vector2.zero']='vector',['UDim2.fromScale']='size',['UDim2.fromOffset']='size',['DateTime.now']='dateTime',['buffer.create']='dataBuffer',['buffer.fromstring']='dataBuffer'},
    typeRoles={}
}

end)()
local ApiCatalog = (function()
-- Generated from public Luau LSP None definitions; names/simple signatures only.
local C={types={},libraries={},globals={},enums={}}
C.types["Accessory"]={parent="Accoutrement",members={["AccessoryType"]="p:EnumAccessoryType"}}
C.types["AccessoryDescription"]={parent="Instance",members={["AccessoryType"]="p:EnumAccessoryType",["AssetId"]="p:number",["GetAppliedInstance"]="m:Instance",["Instance"]="p:Instance",["IsLayered"]="p:boolean",["Order"]="p:number",["Position"]="p:Vector3",["Rotation"]="p:Vector3",["Scale"]="p:Vector3"}}
C.types["AccountService"]={parent="Instance",members={}}
C.types["Accoutrement"]={parent="Instance",members={["AttachmentForward"]="p:Vector3",["AttachmentPoint"]="p:CFrame",["AttachmentPos"]="p:Vector3",["AttachmentRight"]="p:Vector3",["AttachmentUp"]="p:Vector3"}}
C.types["AchievementService"]={parent="Instance",members={}}
C.types["ActivityHistoryEventService"]={parent="Instance",members={}}
C.types["Actor"]={parent="Model",members={["BindToMessage"]="m:RBXScriptConnection",["BindToMessageParallel"]="m:RBXScriptConnection",["SendMessage"]="m:?"}}
C.types["AdGui"]={parent="SurfaceGuiBase",members={["AdShape"]="p:EnumAdShape",["EnableVideoAds"]="p:boolean",["FallbackImage"]="p:ContentId",["FallbackImageContent"]="p:Content",["Status"]="p:EnumAdUnitStatus"}}
C.types["AdPlacement"]={parent="Instance",members={["ActivationInstance"]="p:Instance",["AdFormat"]="p:EnumAdFormat",["PlacementId"]="p:number",["RewardId"]="p:string",["RewardImageContent"]="p:Content",["RewardName"]="p:string",["Visible"]="p:boolean"}}
C.types["AdPortal"]={parent="Instance",members={["Status"]="p:EnumAdUnitStatus"}}
C.types["AdService"]={parent="Instance",members={["CreateAdRewardFromDevProductId"]="m:AdReward",["GetAdAvailabilityNowAsync"]="m:?",["GetCampaignEligibilityAsync"]="m:?",["RegisterAdOpportunityAsync"]="m:nil",["RegisterDisclosureButton"]="m:nil",["RegisterImpressionSource"]="m:nil",["ShowRewardedVideoAdAsync"]="m:EnumShowAdResult",["ShowVideoAd"]="m:nil",["UnregisterAdOpportunity"]="m:nil"}}
C.types["AdvancedDragger"]={parent="Instance",members={}}
C.types["AirController"]={parent="ControllerBase",members={["BalanceMaxTorque"]="p:number",["BalanceSpeed"]="p:number",["LinearImpulse"]="p:Vector3",["MaintainAngularMomentum"]="p:boolean",["MaintainLinearMomentum"]="p:boolean",["MoveMaxForce"]="p:number",["TurnMaxTorque"]="p:number",["TurnSpeedFactor"]="p:number"}}
C.types["AlignOrientation"]={parent="Constraint",members={["AlignType"]="p:EnumAlignType",["CFrame"]="p:CFrame",["LookAtPosition"]="p:Vector3",["MaxAngularVelocity"]="p:number",["MaxTorque"]="p:number",["Mode"]="p:EnumOrientationAlignmentMode",["PrimaryAxis"]="p:Vector3",["PrimaryAxisOnly"]="p:boolean",["ReactionTorqueEnabled"]="p:boolean",["Responsiveness"]="p:number",["RigidityEnabled"]="p:boolean",["SecondaryAxis"]="p:Vector3"}}
C.types["AlignPosition"]={parent="Constraint",members={["ApplyAtCenterOfMass"]="p:boolean",["ForceLimitMode"]="p:EnumForceLimitMode",["ForceRelativeTo"]="p:EnumActuatorRelativeTo",["MaxAxesForce"]="p:Vector3",["MaxForce"]="p:number",["MaxVelocity"]="p:number",["Mode"]="p:EnumPositionAlignmentMode",["Position"]="p:Vector3",["ReactionForceEnabled"]="p:boolean",["Responsiveness"]="p:number",["RigidityEnabled"]="p:boolean"}}
C.types["AnalyticsService"]={parent="Instance",members={["FireCustomEvent"]="m:nil",["FireEvent"]="m:nil",["FireInGameEconomyEvent"]="m:nil",["FireLogEvent"]="m:nil",["FirePlayerProgressionEvent"]="m:nil",["GetDurationLoggerTimestamp"]="m:number",["GetPlayerSegmentsAsync"]="m:?",["LogCustomEvent"]="m:nil",["LogEconomyEvent"]="m:nil",["LogFunnelStepEvent"]="m:nil",["LogJourneyEvent"]="m:nil",["LogOnboardingFunnelStepEvent"]="m:nil",["LogProgressionCompleteEvent"]="m:nil",["LogProgressionEvent"]="m:nil",["LogProgressionFailEvent"]="m:nil",["LogProgressionStartEvent"]="m:nil"}}
C.types["AngularVelocity"]={parent="Constraint",members={["AngularVelocity"]="p:Vector3",["MaxTorque"]="p:number",["ReactionTorqueEnabled"]="p:boolean",["RelativeTo"]="p:EnumActuatorRelativeTo"}}
C.types["AnimatedImageService"]={parent="Instance",members={}}
C.types["Animation"]={parent="Instance",members={["AnimationContent"]="p:Content",["AnimationId"]="p:ContentId"}}
C.types["AnimationClip"]={parent="Instance",members={["Length"]="p:number",["Loop"]="p:boolean",["Priority"]="p:EnumAnimationPriority"}}
C.types["AnimationClipProvider"]={parent="Instance",members={["AddAnimatedImageClipAsync"]="m:nil",["GetAnimatedImageClipFramesAsync"]="m:?",["GetAnimatedImageClipsAsync"]="m:?",["GetAnimatedImageClipsChangedSignal"]="m:RBXScriptSignal",["GetAnimatedImageFrameIndexAtTimeAsync"]="m:number",["GetAnimationClipAsync"]="m:AnimationClip",["GetAnimations"]="m:Instance",["GetAnimationsAsync"]="m:Instance",["GetClipEvaluatorAsync"]="m:ClipEvaluator",["RegisterActiveAnimationClip"]="m:ContentId",["RegisterAnimationClip"]="m:ContentId"}}
C.types["AnimationConstraint"]={parent="Constraint",members={["AngularDamping"]="p:number",["AngularStrength"]="p:number",["IsKinematic"]="p:boolean",["LinearDamping"]="p:number",["LinearStrength"]="p:number",["MaxForce"]="p:number",["MaxTorque"]="p:number",["Transform"]="p:CFrame"}}
C.types["AnimationController"]={parent="Instance",members={["GetPlayingAnimationTracks"]="m:?",["LoadAnimation"]="m:AnimationTrack"}}
C.types["AnimationFromVideoCreatorService"]={parent="Instance",members={}}
C.types["AnimationFromVideoCreatorStudioService"]={parent="Instance",members={}}
C.types["AnimationGraphDefinition"]={parent="AnimationClip",members={}}
C.types["AnimationImportData"]={parent="BaseImportData",members={["ForceNewVersion"]="p:boolean",["VersionedAssetId"]="p:number"}}
C.types["AnimationNode"]={parent="Object",members={}}
C.types["AnimationNodeDefinition"]={parent="Instance",members={["AddInputPin"]="m:nil",["GetOrderedInputPinNames"]="m:?",["InputPinsChanged"]="e:RBXScriptSignal",["NodeId"]="p:string",["NodeType"]="p:EnumAnimationNodeType",["RemoveInputPin"]="m:nil",["SetOrderedInputPinNames"]="m:nil"}}
C.types["AnimationPlayer"]={parent="Instance",members={["AnimationContent"]="p:Content",["AutoPlay"]="p:boolean",["Enabled"]="p:boolean",["Ended"]="e:RBXScriptSignal",["GetParameter"]="m:any",["IsPlaying"]="p:boolean",["Loop"]="p:boolean",["Pause"]="m:nil",["Play"]="m:nil",["SetParameter"]="m:nil",["Speed"]="p:number",["Stop"]="m:nil",["Stopped"]="e:RBXScriptSignal",["TimePosition"]="p:number"}}
C.types["AnimationRigData"]={parent="Instance",members={["Inspect"]="m:?",["LoadFromModel"]="m:boolean"}}
C.types["AnimationStreamTrack"]={parent="Instance",members={["Animation"]="p:TrackerStreamAnimation",["FACSDataLod"]="p:EnumFACSDataLod",["IsPlaying"]="p:boolean",["Priority"]="p:EnumAnimationPriority",["WeightCurrent"]="p:number",["WeightTarget"]="p:number"}}
C.types["AnimationTrack"]={parent="Instance",members={["AdjustSpeed"]="m:nil",["AdjustWeight"]="m:nil",["Animation"]="p:Animation",["DidLoop"]="e:RBXScriptSignal",["Ended"]="e:RBXScriptSignal",["GetInternalDebugData"]="m:?",["GetMarkerReachedSignal"]="m:RBXScriptSignal",["GetParameter"]="m:any",["GetParameterDefaults"]="m:?",["GetTargetInstance"]="m:Instance",["GetTargetNames"]="m:?",["GetTimeOfKeyframe"]="m:number",["IsPlaying"]="p:boolean",["KeyframeReached"]="e:RBXScriptSignal",["Length"]="p:number",["Looped"]="p:boolean",["Play"]="m:nil",["Priority"]="p:EnumAnimationPriority",["SetParameter"]="m:nil",["SetTargetInstance"]="m:nil",["Speed"]="p:number",["Stop"]="m:nil",["Stopped"]="e:RBXScriptSignal",["TimePosition"]="p:number",["WeightCurrent"]="p:number",["WeightTarget"]="p:number"}}
C.types["AnimationValueNodeDefinition"]={parent="Instance",members={["NodeId"]="p:string",["NodeType"]="p:EnumAnimationValueNodeType"}}
C.types["AnimationValueOutputDefinition"]={parent="Instance",members={}}
C.types["Animator"]={parent="Instance",members={["AnimationPlayed"]="e:RBXScriptSignal",["ApplyJointVelocities"]="m:nil",["EvaluationThrottled"]="p:boolean",["GetPlayingAnimationTracks"]="m:?",["GetTrackByAnimationId"]="m:AnimationTrack",["LoadAnimation"]="m:AnimationTrack",["PreferLodEnabled"]="p:boolean",["RegisterEvaluationParallelCallback"]="m:nil",["RootMotion"]="p:CFrame",["RootMotionWeight"]="p:number",["StepAnimations"]="m:nil"}}
C.types["Annotation"]={parent="Instance",members={}}
C.types["AnnotationsService"]={parent="Instance",members={}}
C.types["AppAgeSignalsService"]={parent="Instance",members={}}
C.types["AppHandle"]={parent="Object",members={["Call"]="m:string",["Close"]="m:string",["ExecuteLuau"]="m:string",["RunTest"]="m:string"}}
C.types["AppLifecycleObserverService"]={parent="Instance",members={}}
C.types["AppRatingPromptService"]={parent="Instance",members={}}
C.types["AppStorageService"]={parent="LocalStorageService",members={}}
C.types["AppUpdateService"]={parent="Instance",members={}}
C.types["ArcHandles"]={parent="HandlesBase",members={["Axes"]="p:Axes",["MouseButton1Down"]="e:RBXScriptSignal",["MouseButton1Up"]="e:RBXScriptSignal",["MouseDrag"]="e:RBXScriptSignal",["MouseEnter"]="e:RBXScriptSignal",["MouseLeave"]="e:RBXScriptSignal"}}
C.types["AssetCounterService"]={parent="Instance",members={}}
C.types["AssetDeliveryProxy"]={parent="Instance",members={["Interface"]="p:string",["Port"]="p:number",["StartServer"]="p:boolean"}}
C.types["AssetImportService"]={parent="Instance",members={}}
C.types["AssetImportSession"]={parent="ImportSession",members={}}
C.types["AssetManagerService"]={parent="Instance",members={}}
C.types["AssetPatchSettings"]={parent="Instance",members={["ContentId"]="p:string",["OutputPath"]="p:string",["PatchId"]="p:string"}}
C.types["AssetQualityService"]={parent="Instance",members={}}
C.types["AssetService"]={parent="Instance",members={["ComposeDecalAsync"]="m:nil",["CreateAssetAsync"]="m:?",["CreateAssetVersionAsync"]="m:?",["CreateDataModelContentAsync"]="m:?",["CreateDecalAsync"]="m:Decal",["CreateEditableImage"]="m:EditableImage",["CreateEditableImageAsync"]="m:EditableImage",["CreateEditableMesh"]="m:EditableMesh",["CreateEditableMeshAsync"]="m:EditableMesh",["CreateMeshPartAsync"]="m:MeshPart",["CreatePlaceAsync"]="m:number",["CreatePlaceInPlayerInventoryAsync"]="m:number",["CreateSurfaceAppearanceAsync"]="m:SurfaceAppearance",["CreateTextureAsync"]="m:Texture",["GetAssetIdsForPackage"]="m:?",["GetAssetIdsForPackageAsync"]="m:?",["GetAudioMetadataAsync"]="m:?",["GetBundleDetailsAsync"]="m:?",["GetComposedDecalLayers"]="m:?",["GetCreatorAssetID"]="m:number",["GetGamePlacesAsync"]="m:Instance",["GetLatestVersionUriAsync"]="m:Content",["LoadAssetAsync"]="m:Instance",["PromptCreatePlatformContentAsync"]="m:?",["PromptImportAnimationClipFromVideoAsync"]="m:?",["SavePlaceAsync"]="m:nil",["SearchAudio"]="m:AudioPages",["SearchAudioAsync"]="m:AudioPages"}}
C.types["AssetSoundEffect"]={parent="CustomSoundEffect",members={}}
C.types["Atmosphere"]={parent="Instance",members={["Color"]="p:Color3",["Decay"]="p:Color3",["Density"]="p:number",["Glare"]="p:number",["Haze"]="p:number",["Offset"]="p:number",["StartDistance"]="p:number"}}
C.types["AtmosphereSensor"]={parent="SensorBase",members={["AirDensity"]="p:number",["RelativeWindVelocity"]="p:Vector3"}}
C.types["Attachment"]={parent="Instance",members={["Axis"]="p:Vector3",["CFrame"]="p:CFrame",["GetAxis"]="m:Vector3",["GetConstraints"]="m:?",["GetSecondaryAxis"]="m:Vector3",["Orientation"]="p:Vector3",["Position"]="p:Vector3",["SecondaryAxis"]="p:Vector3",["SetAxis"]="m:nil",["SetSecondaryAxis"]="m:nil",["Visible"]="p:boolean",["WorldAxis"]="p:Vector3",["WorldCFrame"]="p:CFrame",["WorldOrientation"]="p:Vector3",["WorldPosition"]="p:Vector3",["WorldSecondaryAxis"]="p:Vector3"}}
C.types["AudioAnalyzer"]={parent="Instance",members={["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["GetSpectrum"]="m:?",["PeakLevel"]="p:number",["RmsLevel"]="p:number",["SpectrumEnabled"]="p:boolean",["WindowSize"]="p:EnumAudioWindowSize",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioChannelMixer"]={parent="Instance",members={["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Layout"]="p:EnumAudioChannelLayout",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioChannelSplitter"]={parent="Instance",members={["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Layout"]="p:EnumAudioChannelLayout",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioChorus"]={parent="Instance",members={["Bypass"]="p:boolean",["Depth"]="p:number",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Mix"]="p:number",["Rate"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioCompressor"]={parent="Instance",members={["Attack"]="p:number",["Bypass"]="p:boolean",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["MakeupGain"]="p:number",["Ratio"]="p:number",["Release"]="p:number",["Threshold"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioDeviceInput"]={parent="Instance",members={["AccessType"]="p:EnumAccessModifierType",["Active"]="p:boolean",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["GetUserIdAccessList"]="m:?",["Muted"]="p:boolean",["Player"]="p:Player",["SetUserIdAccessList"]="m:nil",["Volume"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioDeviceOutput"]={parent="Instance",members={["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Player"]="p:Player",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioDistortion"]={parent="Instance",members={["Bypass"]="p:boolean",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Level"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioEcho"]={parent="Instance",members={["Bypass"]="p:boolean",["DelayTime"]="p:number",["DryLevel"]="p:number",["Feedback"]="p:number",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["RampTime"]="p:number",["WetLevel"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioEmitter"]={parent="Instance",members={["AcousticSimulationEnabled"]="p:boolean",["AudioInteractionGroup"]="p:string",["DiffractionEnabled"]="p:EnumSimulationMode",["DistanceAttenuationBounds"]="p:NumberRange",["DistanceAttenuationMode"]="p:EnumDistanceAttenuationMode",["GetAngleAttenuation"]="m:?",["GetAudibilityFor"]="m:number",["GetConnectedWires"]="m:?",["GetDistanceAttenuation"]="m:?",["GetInputPins"]="m:?",["GetInteractingListeners"]="m:?",["GetOutputPins"]="m:?",["OcclusionEnabled"]="p:EnumSimulationMode",["PositionInstance"]="p:Instance",["PositionType"]="p:EnumEmitterPositionType",["ReverbEnabled"]="p:EnumSimulationMode",["SetAngleAttenuation"]="m:nil",["SetDistanceAttenuation"]="m:nil",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioEqualizer"]={parent="Instance",members={["Bypass"]="p:boolean",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["HighGain"]="p:number",["LowGain"]="p:number",["MidGain"]="p:number",["MidRange"]="p:NumberRange",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioFader"]={parent="Instance",members={["Bypass"]="p:boolean",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Volume"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioFilter"]={parent="Instance",members={["Bypass"]="p:boolean",["FilterType"]="p:EnumAudioFilterType",["Frequency"]="p:number",["Gain"]="p:number",["GetConnectedWires"]="m:?",["GetGainAt"]="m:number",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Q"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioFlanger"]={parent="Instance",members={["Bypass"]="p:boolean",["Depth"]="p:number",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Mix"]="p:number",["Rate"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioFocusService"]={parent="Instance",members={}}
C.types["AudioGate"]={parent="Instance",members={["Attack"]="p:number",["Bypass"]="p:boolean",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Release"]="p:number",["Threshold"]="p:NumberRange",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioLimiter"]={parent="Instance",members={["Bypass"]="p:boolean",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["MaxLevel"]="p:number",["Release"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioListener"]={parent="Instance",members={["AcousticSimulationEnabled"]="p:boolean",["AudioInteractionGroup"]="p:string",["DiffractionEnabled"]="p:EnumSimulationMode",["GetAngleAttenuation"]="m:?",["GetAudibilityFor"]="m:number",["GetConnectedWires"]="m:?",["GetDistanceAttenuation"]="m:?",["GetInputPins"]="m:?",["GetInteractingEmitters"]="m:?",["GetOutputPins"]="m:?",["OcclusionEnabled"]="p:EnumSimulationMode",["PositionInstance"]="p:Instance",["PositionType"]="p:EnumListenerPositionType",["ReverbEnabled"]="p:EnumSimulationMode",["SetAngleAttenuation"]="m:nil",["SetDistanceAttenuation"]="m:nil",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioPages"]={parent="Pages",members={}}
C.types["AudioPitchShifter"]={parent="Instance",members={["Bypass"]="p:boolean",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Pitch"]="p:number",["WindowSize"]="p:EnumAudioWindowSize",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioPlayer"]={parent="Instance",members={["Asset"]="p:ContentId",["AudioContent"]="p:Content",["AutoLoad"]="p:boolean",["AutoPlay"]="p:boolean",["Cancel"]="m:boolean",["Ended"]="e:RBXScriptSignal",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["GetWaveformAsync"]="m:?",["IsPlaying"]="p:boolean",["IsReady"]="p:boolean",["LoopRegion"]="p:NumberRange",["Looped"]="e:RBXScriptSignal",["Looping"]="p:boolean",["Play"]="m:number",["PlaybackRegion"]="p:NumberRange",["PlaybackSpeed"]="p:number",["Stop"]="m:number",["TimeLength"]="p:number",["TimePosition"]="p:number",["Volume"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioRecorder"]={parent="Instance",members={["CanRecordAsync"]="m:boolean",["Clear"]="m:nil",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["GetTemporaryContent"]="m:Content",["GetUnrecordableInstancesAsync"]="m:?",["IsRecording"]="p:boolean",["Layout"]="p:EnumAudioChannelLayout",["RecordAsync"]="m:nil",["Stop"]="m:nil",["TimeLength"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioReverb"]={parent="Instance",members={["Bypass"]="p:boolean",["DecayRatio"]="p:number",["DecayTime"]="p:number",["Density"]="p:number",["Diffusion"]="p:number",["DryLevel"]="p:number",["EarlyDelayTime"]="p:number",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["HighCutFrequency"]="p:number",["LateDelayTime"]="p:number",["LowShelfFrequency"]="p:number",["LowShelfGain"]="p:number",["ReferenceFrequency"]="p:number",["WetLevel"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioSearchParams"]={parent="Instance",members={["Album"]="p:string",["Artist"]="p:string",["AudioSubType"]="p:EnumAudioSubType",["MaxDuration"]="p:number",["MaxPageSize"]="p:number",["MinDuration"]="p:number",["SearchKeyword"]="p:string",["SortType"]="p:EnumAudioSortType",["Tag"]="p:string",["Title"]="p:string"}}
C.types["AudioSpeechToText"]={parent="Instance",members={["Enabled"]="p:boolean",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Text"]="p:string",["VoiceDetected"]="p:boolean",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioStreamReader"]={parent="Instance",members={["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Layout"]="p:EnumAudioChannelLayout",["Peek"]="m:number",["Read"]="m:number",["SampleFormat"]="p:EnumAudioSampleFormat",["SampleRate"]="p:number",["WindowSize"]="p:EnumAudioWindowSize",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioStreamWriter"]={parent="Instance",members={["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Layout"]="p:EnumAudioChannelLayout",["SampleFormat"]="p:EnumAudioSampleFormat",["SampleRate"]="p:number",["Space"]="m:number",["WindowSize"]="p:EnumAudioWindowSize",["WiringChanged"]="e:RBXScriptSignal",["Write"]="m:number"}}
C.types["AudioTextToSpeech"]={parent="Instance",members={["AutoLocalize"]="p:boolean",["Ended"]="e:RBXScriptSignal",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["GetWaveformAsync"]="m:?",["IsLoaded"]="p:boolean",["IsPlaying"]="p:boolean",["LoadAsync"]="m:EnumAssetFetchStatus",["Looped"]="e:RBXScriptSignal",["Looping"]="p:boolean",["Pause"]="m:nil",["Pitch"]="p:number",["Play"]="m:nil",["PlaybackSpeed"]="p:number",["Speed"]="p:number",["Text"]="p:string",["TimeLength"]="p:number",["TimePosition"]="p:number",["Unload"]="m:nil",["VoiceId"]="p:string",["Volume"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioTremolo"]={parent="Instance",members={["Bypass"]="p:boolean",["Depth"]="p:number",["Duty"]="p:number",["Frequency"]="p:number",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["Shape"]="p:number",["Skew"]="p:number",["Square"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AudioWindSynthesizer"]={parent="Instance",members={["Enabled"]="p:boolean",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["PositionInstance"]="p:Instance",["PositionType"]="p:EnumAudioPositionType",["Profile"]="p:EnumWindSoundProfile",["Volume"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["AuroraScript"]={parent="LuaSourceContainer",members={["AddTo"]="m:nil",["EnableCulling"]="p:boolean",["EnableLOD"]="p:boolean",["IsOnInstance"]="m:boolean",["LODCriticality"]="p:number",["Priority"]="p:number",["RemoveFrom"]="m:nil",["SignalFired"]="m:RBXScriptSignal",["Source"]="p:ProtectedString"}}
C.types["AuroraScriptObject"]={parent="Instance",members={["FrameId"]="p:number",["LODLevel"]="p:number",["PriorFrameInvoked"]="p:number"}}
C.types["AuroraScriptService"]={parent="Instance",members={["FindBinding"]="m:Object",["FindBindings"]="m:?",["GetAllCollections"]="m:?",["GetLocalFrameId"]="m:number",["SendMessage"]="m:nil",["getBehaviors"]="m:?",["getBehaviorsForInstance"]="m:?",["getInstancesForBehavior"]="m:?"}}
C.types["AuroraService"]={parent="Instance",members={["FixedRateTick"]="e:RBXScriptSignal",["GetPredictedInstances"]="m:?",["GetRemoteWorldStepId"]="m:number",["GetServerView"]="m:Instance",["GetWorldStepId"]="m:number",["HashRoundingPoint"]="p:number",["IgnoreRotation"]="p:boolean",["IsInstancePredicted"]="m:boolean",["LockStepIdOffset"]="p:boolean",["PlayInputRecording"]="m:nil",["RollbackOffset"]="p:number",["SetReplicationLag"]="m:nil",["ShowDebugVisualizer"]="m:nil",["StartInputRecording"]="m:nil",["StartPrediction"]="m:nil",["Step"]="e:RBXScriptSignal",["StepPhysics"]="m:nil",["StopInputRecording"]="m:nil",["StopPrediction"]="m:nil",["UpdateProperties"]="m:nil"}}
C.types["AvatarAbilityRules"]={parent="Instance",members={}}
C.types["AvatarAccessoryRules"]={parent="Instance",members={["AccessoryMode"]="p:EnumAvatarSettingsAccessoryMode",["BackAccessoryOverride"]="p:number",["EnableEmissives"]="p:boolean",["EnableSound"]="p:boolean",["EnableSpawnEffects"]="p:boolean",["EnableVFX"]="p:boolean",["FaceAccessoryOverride"]="p:number",["FrontAccessoryOverride"]="p:number",["HairAccessoryOverride"]="p:number",["HeadAccessoryOverride"]="p:number",["LimitBounds"]="p:Vector3",["LimitMethod"]="p:EnumAvatarSettingsAccessoryLimitMethod",["NeckAccessoryOverride"]="p:number",["ShoulderAccessoryOverride"]="p:number",["WaistAccessoryOverride"]="p:number"}}
C.types["AvatarAnimationRules"]={parent="Instance",members={["AnimationPacksMode"]="p:EnumAvatarSettingsAnimationPacksMode",["CheerEmoteOverride"]="p:number",["ClimbAnimationOverride"]="p:number",["Dance2EmoteOverride"]="p:number",["Dance3EmoteOverride"]="p:number",["DanceEmoteOverride"]="p:number",["FallAnimationOverride"]="p:number",["IdleAltAnimationOverride"]="p:number",["IdleAnimationOverride"]="p:number",["JumpAnimationOverride"]="p:number",["LaughEmoteOverride"]="p:number",["MoodAnimationOverride"]="p:number",["PointEmoteOverride"]="p:number",["RunAnimationOverride"]="p:number",["SwimAnimationOverride"]="p:number",["SwimIdleAnimationOverride"]="p:number",["WalkAnimationOverride"]="p:number",["WaveEmoteOverride"]="p:number"}}
C.types["AvatarBodyRules"]={parent="Instance",members={["AvatarType"]="p:EnumGameAvatarType",["BuildMode"]="p:EnumAvatarSettingsBuildMode",["CustomBuildBodyType"]="p:NumberRange",["CustomBuildHead"]="p:NumberRange",["CustomBuildHeight"]="p:NumberRange",["CustomBuildProportions"]="p:NumberRange",["CustomBuildWidth"]="p:NumberRange",["CustomWorldHeight"]="p:NumberRange",["HeadOverride"]="p:number",["LeftArmOverride"]="p:number",["LeftLegOverride"]="p:number",["RightArmOverride"]="p:number",["RightLegOverride"]="p:number",["ScaleMode"]="p:EnumAvatarSettingsScaleMode",["TorsoOverride"]="p:number"}}
C.types["AvatarChatService"]={parent="Instance",members={}}
C.types["AvatarClothingRules"]={parent="Instance",members={["ClassicPantsOverride"]="p:number",["ClassicShirtOverride"]="p:number",["ClassicTShirtOverride"]="p:number",["ClothingMode"]="p:EnumAvatarSettingsClothingMode",["DressSkirtAccessoryOverride"]="p:number",["JacketAccessoryOverride"]="p:number",["LeftShoeAccessoryOverride"]="p:number",["LimitBounds"]="p:Vector3",["PantsAccessoryOverride"]="p:number",["RightShoeAccessoryOverride"]="p:number",["ShirtAccessoryOverride"]="p:number",["ShortsAccessoryOverride"]="p:number",["SweaterAccessoryOverride"]="p:number",["TShirtAccessoryOverride"]="p:number"}}
C.types["AvatarCollisionRules"]={parent="Instance",members={["BodyPartsCollidableOnDeath"]="p:boolean",["CollisionMode"]="p:EnumAvatarSettingsCollisionMode",["HitboxSize"]="p:Vector3",["SingleColliderSize"]="p:Vector3",["TouchAndQueryDetectionMode"]="p:EnumAvatarSettingsTouchAndQueryDetectionMode"}}
C.types["AvatarCreationService"]={parent="Instance",members={["AutoSetupAvatarAsync"]="m:string",["AutoSetupAvatarNewAsync"]="m:string",["AvatarAssetModerationCompleted"]="e:RBXScriptSignal",["AvatarModerationCompleted"]="e:RBXScriptSignal",["AvatarOutfitModerationCompleted"]="e:RBXScriptSignal",["ClearMockSelfieInput"]="m:nil",["GenerateAvatar2DPreviewAsync"]="m:string",["GenerateAvatarAsync"]="m:string",["GetBatchTokenDetailsAsync"]="m:?",["GetValidationRules"]="m:?",["LoadAvatar2DPreviewAsync"]="m:EditableImage",["LoadGeneratedAvatarAsync"]="m:HumanoidDescription",["PrepareAvatarForPreviewAsync"]="m:nil",["PromptCreateAvatarAssetAsync"]="m:?",["PromptCreateAvatarAsync"]="m:?",["PromptCreateMakeupAsync"]="m:?",["PromptSelectAvatarGenerationImageAsync"]="m:string",["RequestAvatarGenerationSessionAsync"]="m:?",["SetMockSelfieInput"]="m:nil",["ValidateUGCAccessoryAsync"]="m:?",["ValidateUGCBodyPartAsync"]="m:?",["ValidateUGCFullBodyAsync"]="m:?"}}
C.types["AvatarEditorService"]={parent="Instance",members={["CheckApplyDefaultClothing"]="m:HumanoidDescription",["CheckApplyDefaultClothingAsync"]="m:HumanoidDescription",["ConformToAvatarRules"]="m:HumanoidDescription",["ConformToAvatarRulesAsync"]="m:HumanoidDescription",["GetAccessoryType"]="m:EnumAccessoryType",["GetAvatarRules"]="m:?",["GetAvatarRulesAsync"]="m:?",["GetBatchItemDetails"]="m:?",["GetBatchItemDetailsAsync"]="m:?",["GetBundlesByAssetIdAsync"]="m:CatalogPages",["GetFavorite"]="m:boolean",["GetFavoriteAsync"]="m:boolean",["GetHeadShapesAsync"]="m:?",["GetInventory"]="m:InventoryPages",["GetInventoryAsync"]="m:InventoryPages",["GetItemDetails"]="m:?",["GetItemDetailsAsync"]="m:?",["GetOutfitDetails"]="m:?",["GetOutfitDetailsAsync"]="m:?",["GetOutfits"]="m:OutfitPages",["GetOutfitsAsync"]="m:OutfitPages",["GetRecommendedAssets"]="m:?",["GetRecommendedAssetsAsync"]="m:?",["GetRecommendedBundles"]="m:?",["GetRecommendedBundlesAsync"]="m:?",["PromptAllowInventoryReadAccess"]="m:nil",["PromptAllowInventoryReadAccessCompleted"]="e:RBXScriptSignal",["PromptCreateOutfit"]="m:nil",["PromptCreateOutfitCompleted"]="e:RBXScriptSignal",["PromptDeleteOutfit"]="m:nil",["PromptDeleteOutfitCompleted"]="e:RBXScriptSignal",["PromptRenameOutfit"]="m:nil",["PromptRenameOutfitCompleted"]="e:RBXScriptSignal",["PromptSaveAvatar"]="m:nil",["PromptSaveAvatarCompleted"]="e:RBXScriptSignal",["PromptSetFavorite"]="m:nil",["PromptSetFavoriteCompleted"]="e:RBXScriptSignal",["PromptUpdateOutfit"]="m:nil",["PromptUpdateOutfitCompleted"]="e:RBXScriptSignal",["SearchCatalog"]="m:CatalogPages",["SearchCatalogAsync"]="m:CatalogPages"}}
C.types["AvatarEffectDescription"]={parent="Instance",members={["AssetId"]="p:number",["EffectType"]="p:EnumAvatarEffectType"}}
C.types["AvatarImportService"]={parent="Instance",members={}}
C.types["AvatarRules"]={parent="Instance",members={}}
C.types["AvatarSettings"]={parent="Instance",members={}}
C.types["Axes"]={parent=nil,members={["Back"]="p:boolean",["Bottom"]="p:boolean",["Front"]="p:boolean",["Left"]="p:boolean",["Right"]="p:boolean",["Top"]="p:boolean",["X"]="p:boolean",["Y"]="p:boolean",["Z"]="p:boolean"}}
C.types["BackendReplicatedStorage"]={parent="Instance",members={}}
C.types["BackendServerScriptService"]={parent="Instance",members={}}
C.types["BackendServerStorage"]={parent="Instance",members={}}
C.types["Backpack"]={parent="Instance",members={}}
C.types["BackpackItem"]={parent="Model",members={["TextureContent"]="p:Content",["TextureId"]="p:ContentId"}}
C.types["BadgeService"]={parent="Instance",members={["AwardBadge"]="m:boolean",["AwardBadgeAsync"]="m:boolean",["CheckUserBadgesAsync"]="m:?",["GetBadgeInfoAsync"]="m:?",["GetUserBadgesAsync"]="m:?",["IsDisabled"]="m:boolean",["IsLegal"]="m:boolean",["UserHasBadge"]="m:boolean",["UserHasBadgeAsync"]="m:boolean"}}
C.types["BallSocketConstraint"]={parent="Constraint",members={["LimitsEnabled"]="p:boolean",["MaxFrictionTorque"]="p:number",["Radius"]="p:number",["Restitution"]="p:number",["TwistLimitsEnabled"]="p:boolean",["TwistLowerAngle"]="p:number",["TwistUpperAngle"]="p:number",["UpperAngle"]="p:number"}}
C.types["BanHistoryPages"]={parent="Pages",members={}}
C.types["BaseCoreGuiConfiguration"]={parent="Instance",members={["Enabled"]="p:boolean"}}
C.types["BaseImportData"]={parent="Instance",members={["Id"]="p:string",["ImportName"]="p:string",["ShouldImport"]="p:boolean",["StatusRemoved"]="e:RBXScriptSignal",["StatusReported"]="e:RBXScriptSignal"}}
C.types["BasePart"]={parent="PVInstance",members={["Anchored"]="p:boolean",["AngularAccelerationToTorque"]="m:Vector3",["ApplyAngularImpulse"]="m:nil",["ApplyImpulse"]="m:nil",["ApplyImpulseAtPosition"]="m:nil",["AssemblyAngularVelocity"]="p:Vector3",["AssemblyCenterOfMass"]="p:Vector3",["AssemblyLinearVelocity"]="p:Vector3",["AssemblyMass"]="p:number",["AssemblyRootPart"]="p:BasePart",["AudioCanCollide"]="p:boolean",["BackSurface"]="p:EnumSurfaceType",["BindToCollisionSummaries"]="m:RBXScriptConnection",["BottomSurface"]="p:EnumSurfaceType",["BreakJoints"]="m:nil",["BrickColor"]="p:BrickColor",["CFrame"]="p:CFrame",["CanCollide"]="p:boolean",["CanCollideWith"]="m:boolean",["CanQuery"]="p:boolean",["CanSetNetworkOwnership"]="m:?",["CanTouch"]="p:boolean",["CastShadow"]="p:boolean",["CenterOfMass"]="p:Vector3",["CollisionGroup"]="p:string",["Color"]="p:Color3",["CurrentPhysicalProperties"]="p:PhysicalProperties",["CustomPhysicalProperties"]="p:PhysicalProperties",["EnableFluidForces"]="p:boolean",["ExtentsCFrame"]="p:CFrame",["ExtentsSize"]="p:Vector3",["FrontSurface"]="p:EnumSurfaceType",["GetClosestPointOnSurface"]="m:Vector3",["GetConnectedParts"]="m:?",["GetJoints"]="m:?",["GetMass"]="m:number",["GetNetworkOwner"]="m:Player",["GetNetworkOwnershipAuto"]="m:boolean",["GetNoCollisionConstraints"]="m:?",["GetRenderCFrame"]="m:CFrame",["GetRootPart"]="m:BasePart",["GetTouchingParts"]="m:?",["GetVelocityAtPosition"]="m:Vector3",["IntersectAsync"]="m:Instance",["IsGrounded"]="m:boolean",["LeftSurface"]="p:EnumSurfaceType",["LocalTransparencyModifier"]="p:number",["Locked"]="p:boolean",["MakeJoints"]="m:nil",["Mass"]="p:number",["Massless"]="p:boolean",["Material"]="p:EnumMaterial",["MaterialVariant"]="p:string",["Orientation"]="p:Vector3",["PivotOffset"]="p:CFrame",["Position"]="p:Vector3",["ReceiveAge"]="p:number",["Reflectance"]="p:number",["Resize"]="m:boolean",["ResizeIncrement"]="p:number",["ResizeableFaces"]="p:Faces",["RightSurface"]="p:EnumSurfaceType",["RootPriority"]="p:number",["Rotation"]="p:Vector3",["SetNetworkOwner"]="m:nil",["SetNetworkOwnershipAuto"]="m:nil",["Size"]="p:Vector3",["SubtractAsync"]="m:UnionOperation",["TopSurface"]="p:EnumSurfaceType",["TorqueToAngularAcceleration"]="m:Vector3",["TouchEnded"]="e:RBXScriptSignal",["Touched"]="e:RBXScriptSignal",["Transparency"]="p:number",["UnionAsync"]="m:UnionOperation",["breakJoints"]="m:nil",["getMass"]="m:number",["makeJoints"]="m:nil",["resize"]="m:boolean"}}
C.types["BasePlayerGui"]={parent="Instance",members={["GetGuiObjectsAtPosition"]="m:?",["GetGuiObjectsInCircle"]="m:?"}}
C.types["BaseRemoteEvent"]={parent="Instance",members={}}
C.types["BaseScript"]={parent="LuaSourceContainer",members={["Disabled"]="p:boolean",["Enabled"]="p:boolean",["RunContext"]="p:EnumRunContext"}}
C.types["BaseWrap"]={parent="Instance",members={["CageMeshContent"]="p:Content",["CageMeshId"]="p:ContentId",["CageOrigin"]="p:CFrame",["CageOriginWorld"]="p:CFrame",["ImportOrigin"]="p:CFrame",["ImportOriginWorld"]="p:CFrame"}}
C.types["Beam"]={parent="Instance",members={["Attachment0"]="p:Attachment",["Attachment1"]="p:Attachment",["Brightness"]="p:number",["Color"]="p:ColorSequence",["CurveSize0"]="p:number",["CurveSize1"]="p:number",["Enabled"]="p:boolean",["FaceCamera"]="p:boolean",["LightEmission"]="p:number",["LightInfluence"]="p:number",["LocalTransparencyModifier"]="p:number",["Segments"]="p:number",["SetTextureOffset"]="m:nil",["Texture"]="p:ContentId",["TextureContent"]="p:Content",["TextureLength"]="p:number",["TextureMode"]="p:EnumTextureMode",["TextureSpeed"]="p:number",["Transparency"]="p:NumberSequence",["Width0"]="p:number",["Width1"]="p:number",["ZOffset"]="p:number"}}
C.types["BevelMesh"]={parent="DataModelMesh",members={}}
C.types["BillboardGui"]={parent="LayerCollector",members={["Active"]="p:boolean",["Adornee"]="p:Instance",["AlwaysOnTop"]="p:boolean",["Brightness"]="p:number",["ClipsDescendants"]="p:boolean",["CurrentDistance"]="p:number",["DistanceStep"]="p:number",["ExtentsOffset"]="p:Vector3",["ExtentsOffsetWorldSpace"]="p:Vector3",["LightInfluence"]="p:number",["MaxDistance"]="p:number",["PlayerToHideFrom"]="p:Instance",["Size"]="p:UDim2",["SizeOffset"]="p:Vector2",["StudsOffset"]="p:Vector3",["StudsOffsetWorldSpace"]="p:Vector3"}}
C.types["BinaryStringValue"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal"}}
C.types["BindableEvent"]={parent="Instance",members={["Event"]="e:RBXScriptSignal",["Fire"]="m:?"}}
C.types["BindableFunction"]={parent="Instance",members={["Invoke"]="m:?",["OnInvoke"]="p:?"}}
C.types["BlockMesh"]={parent="BevelMesh",members={}}
C.types["BloomEffect"]={parent="PostEffect",members={["Intensity"]="p:number",["Size"]="p:number",["Threshold"]="p:number"}}
C.types["BlurEffect"]={parent="PostEffect",members={["Size"]="p:number"}}
C.types["BodyAngularVelocity"]={parent="BodyMover",members={["AngularVelocity"]="p:Vector3",["MaxTorque"]="p:Vector3",["P"]="p:number"}}
C.types["BodyColors"]={parent="CharacterAppearance",members={["HeadColor"]="p:BrickColor",["HeadColor3"]="p:Color3",["LeftArmColor"]="p:BrickColor",["LeftArmColor3"]="p:Color3",["LeftLegColor"]="p:BrickColor",["LeftLegColor3"]="p:Color3",["RightArmColor"]="p:BrickColor",["RightArmColor3"]="p:Color3",["RightLegColor"]="p:BrickColor",["RightLegColor3"]="p:Color3",["TorsoColor"]="p:BrickColor",["TorsoColor3"]="p:Color3"}}
C.types["BodyForce"]={parent="BodyMover",members={["Force"]="p:Vector3"}}
C.types["BodyGyro"]={parent="BodyMover",members={["CFrame"]="p:CFrame",["D"]="p:number",["MaxTorque"]="p:Vector3",["P"]="p:number"}}
C.types["BodyMover"]={parent="Instance",members={}}
C.types["BodyPartDescription"]={parent="Instance",members={["AssetId"]="p:number",["BodyPart"]="p:EnumBodyPart",["Color"]="p:Color3",["HeadShape"]="p:string",["Instance"]="p:Instance"}}
C.types["BodyPosition"]={parent="BodyMover",members={["D"]="p:number",["GetLastForce"]="m:Vector3",["MaxForce"]="p:Vector3",["P"]="p:number",["Position"]="p:Vector3",["ReachedTarget"]="e:RBXScriptSignal",["lastForce"]="m:Vector3"}}
C.types["BodyThrust"]={parent="BodyMover",members={["Force"]="p:Vector3",["Location"]="p:Vector3"}}
C.types["BodyVelocity"]={parent="BodyMover",members={["GetLastForce"]="m:Vector3",["MaxForce"]="p:Vector3",["P"]="p:number",["Velocity"]="p:Vector3",["lastForce"]="m:Vector3"}}
C.types["Bone"]={parent="Attachment",members={["Transform"]="p:CFrame",["TransformedCFrame"]="p:CFrame",["TransformedWorldCFrame"]="p:CFrame"}}
C.types["BoolValue"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["Value"]="p:boolean"}}
C.types["BoxHandleAdornment"]={parent="HandleAdornment",members={["DoubleSided"]="p:boolean",["Shading"]="p:EnumAdornShading",["Size"]="p:Vector3"}}
C.types["BranchService"]={parent="Instance",members={}}
C.types["Breakpoint"]={parent="Instance",members={}}
C.types["BrickColor"]={parent=nil,members={["Color"]="p:Color3",["Name"]="p:string",["Number"]="p:number",["b"]="p:number",["g"]="p:number",["r"]="p:number"}}
C.types["BrickColorValue"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["Value"]="p:BrickColor"}}
C.types["BrowserService"]={parent="Instance",members={}}
C.types["BubbleChatConfiguration"]={parent="TextChatConfigurations",members={["AdorneeName"]="p:string",["BackgroundColor3"]="p:Color3",["BackgroundTransparency"]="p:number",["BubbleDuration"]="p:number",["BubblesSpacing"]="p:number",["Enabled"]="p:boolean",["Font"]="p:EnumFont",["FontFace"]="p:Font",["LocalPlayerStudsOffset"]="p:Vector3",["MaxBubbles"]="p:number",["MaxDistance"]="p:number",["MinimizeDistance"]="p:number",["TailVisible"]="p:boolean",["TextColor3"]="p:Color3",["TextSize"]="p:number",["VerticalStudsOffset"]="p:number"}}
C.types["BubbleChatMessageProperties"]={parent="TextChatMessageProperties",members={["BackgroundColor3"]="p:Color3",["BackgroundTransparency"]="p:number",["FontFace"]="p:Font",["TailVisible"]="p:boolean",["TextColor3"]="p:Color3",["TextSize"]="p:number"}}
C.types["BugReporterService"]={parent="Instance",members={}}
C.types["BuoyancySensor"]={parent="SensorBase",members={["FullySubmerged"]="p:boolean",["TouchingSurface"]="p:boolean"}}
C.types["CFrame"]={parent=nil,members={["FuzzyEq"]="m:boolean",["GetComponents"]="m:?",["Inverse"]="m:CFrame",["Lerp"]="m:CFrame",["LookVector"]="p:Vector3",["Orthonormalize"]="m:CFrame",["PointToObjectSpace"]="m:?",["PointToWorldSpace"]="m:?",["Position"]="p:Vector3",["RightVector"]="p:Vector3",["Rotation"]="p:CFrame",["ToAxisAngle"]="m:?",["ToEulerAngles"]="m:?",["ToEulerAnglesXYZ"]="m:?",["ToEulerAnglesYXZ"]="m:?",["ToObjectSpace"]="m:?",["ToOrientation"]="m:?",["ToWorldSpace"]="m:?",["UpVector"]="p:Vector3",["VectorToObjectSpace"]="m:?",["VectorToWorldSpace"]="m:?",["X"]="p:number",["XVector"]="p:Vector3",["Y"]="p:number",["YVector"]="p:Vector3",["Z"]="p:number",["ZVector"]="p:Vector3",["components"]="m:?",["inverse"]="m:CFrame",["lerp"]="m:CFrame",["pointToObjectSpace"]="m:Vector3",["pointToWorldSpace"]="m:Vector3",["toAxisAngle"]="m:?",["toEulerAnglesXYZ"]="m:?",["toObjectSpace"]="m:CFrame",["toWorldSpace"]="m:CFrame",["vectorToObjectSpace"]="m:Vector3",["vectorToWorldSpace"]="m:Vector3"}}
C.types["CFrameValue"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["Value"]="p:CFrame"}}
C.types["CSGDictionaryService"]={parent="FlyweightService",members={}}
C.types["CacheableContentProvider"]={parent="Instance",members={}}
C.types["CallingService"]={parent="Instance",members={}}
C.types["CalloutService"]={parent="Instance",members={}}
C.types["Camera"]={parent="PVInstance",members={["CFrame"]="p:CFrame",["CameraSubject"]="p:?",["CameraType"]="p:EnumCameraType",["DiagonalFieldOfView"]="p:number",["FieldOfView"]="p:number",["FieldOfViewMode"]="p:EnumFieldOfViewMode",["Focus"]="p:CFrame",["GetLargestCutoffDistance"]="m:number",["GetPanSpeed"]="m:number",["GetPartsObscuringTarget"]="m:?",["GetRenderCFrame"]="m:CFrame",["GetRoll"]="m:number",["GetTiltSpeed"]="m:number",["HeadLocked"]="p:boolean",["HeadScale"]="p:number",["Interpolate"]="m:nil",["InterpolationFinished"]="e:RBXScriptSignal",["MaxAxisFieldOfView"]="p:number",["NearPlaneZ"]="p:number",["OrthographicMode"]="p:EnumOrthographicMode",["OrthographicSize"]="p:number",["PanUnits"]="m:nil",["ProjectionType"]="p:EnumProjectionType",["ScreenPointToRay"]="m:Ray",["SetCameraPanMode"]="m:nil",["SetRoll"]="m:nil",["TiltUnits"]="m:boolean",["VRTiltAndRollEnabled"]="p:boolean",["ViewStretch"]="p:number",["ViewportPointToRay"]="m:Ray",["ViewportSize"]="p:Vector2",["WorldToScreenPoint"]="m:?",["WorldToViewportPoint"]="m:?",["ZoomToExtents"]="m:nil"}}
C.types["CanvasGroup"]={parent="GuiObject",members={["GroupColor3"]="p:Color3",["GroupTransparency"]="p:number"}}
C.types["Capture"]={parent="Object",members={["CaptureTime"]="p:DateTime",["CaptureType"]="p:EnumCaptureType",["LocalId"]="p:string",["SourcePlaceId"]="p:number",["SourceUniverseId"]="p:number"}}
C.types["CaptureService"]={parent="Instance",members={["CaptureBegan"]="e:RBXScriptSignal",["CaptureEnded"]="e:RBXScriptSignal",["CaptureScreenshot"]="m:nil",["CheckUploadCaptureStatusAsync"]="m:?",["GetDeviceInfo"]="m:?",["InternalCheckPlayabilityAsync"]="m:boolean",["InternalGetStartPlaceIdAsync"]="m:number",["PromptCaptureGalleryPermissionAsync"]="m:boolean",["PromptSaveCapturesToGallery"]="m:nil",["PromptShareCapture"]="m:nil",["ReadCapturesFromGalleryAsync"]="m:?",["StartUploadCaptureAsync"]="m:?",["StartVideoCaptureAsync"]="m:EnumVideoCaptureStartedResult",["StopVideoCapture"]="m:nil",["TakeCapture"]="m:?",["TakeScreenshotCaptureAsync"]="m:nil",["UploadCaptureAsync"]="m:?",["UserCaptureSaved"]="e:RBXScriptSignal"}}
C.types["CapturesPages"]={parent="Pages",members={}}
C.types["CapturesViewConfiguration"]={parent="BaseCoreGuiConfiguration",members={["Open"]="p:boolean"}}
C.types["CatalogPages"]={parent="Pages",members={}}
C.types["CatalogSearchParams"]={parent=nil,members={["AssetTypes"]="p:?",["BundleTypes"]="p:?",["CategoryFilter"]="p:EnumCatalogCategoryFilter",["CreatorId"]="p:number",["CreatorName"]="p:string",["CreatorType"]="p:EnumCreatorTypeFilter",["IncludeOffSale"]="p:boolean",["Limit"]="p:number",["MaxPrice"]="p:number",["MinPrice"]="p:number",["SalesTypeFilter"]="p:EnumSalesTypeFilter",["SearchKeyword"]="p:string",["SortAggregation"]="p:EnumCatalogSortAggregation",["SortType"]="p:EnumCatalogSortType"}}
C.types["ChangeHistoryService"]={parent="Instance",members={}}
C.types["ChangeHistoryStreamingService"]={parent="Instance",members={}}
C.types["ChannelSelectorSoundEffect"]={parent="CustomSoundEffect",members={["Channel"]="p:number"}}
C.types["ChannelTabsConfiguration"]={parent="TextChatConfigurations",members={["AbsolutePosition"]="p:Vector2",["AbsoluteSize"]="p:Vector2",["BackgroundColor3"]="p:Color3",["BackgroundTransparency"]="p:number",["Enabled"]="p:boolean",["FontFace"]="p:Font",["HoverBackgroundColor3"]="p:Color3",["SelectedTabTextColor3"]="p:Color3",["TextColor3"]="p:Color3",["TextSize"]="p:number",["TextStrokeColor3"]="p:Color3",["TextStrokeTransparency"]="p:number"}}
C.types["CharacterAppearance"]={parent="Instance",members={}}
C.types["CharacterMesh"]={parent="CharacterAppearance",members={["BaseTextureContent"]="p:Content",["BaseTextureId"]="p:number",["BodyPart"]="p:EnumBodyPart",["MeshContent"]="p:Content",["MeshId"]="p:number",["OverlayTextureContent"]="p:Content",["OverlayTextureId"]="p:number"}}
C.types["Chat"]={parent="Instance",members={["BubbleChatEnabled"]="p:boolean",["CanUserChatAsync"]="m:boolean",["CanUsersChatAsync"]="m:boolean",["Chat"]="m:nil",["Chatted"]="e:RBXScriptSignal",["FilterStringAsync"]="m:string",["FilterStringForBroadcast"]="m:string",["FilterStringForPlayerAsync"]="m:string",["InvokeChatCallback"]="m:?",["LoadDefaultChat"]="p:boolean",["RegisterChatCallback"]="m:nil",["SetBubbleChatSettings"]="m:nil"}}
C.types["ChatInputBarConfiguration"]={parent="TextChatConfigurations",members={["AbsolutePosition"]="p:Vector2",["AbsoluteSize"]="p:Vector2",["AutocompleteEnabled"]="p:boolean",["BackgroundColor3"]="p:Color3",["BackgroundTransparency"]="p:number",["Enabled"]="p:boolean",["FontFace"]="p:Font",["IsFocused"]="p:boolean",["KeyboardKeyCode"]="p:EnumKeyCode",["PlaceholderColor3"]="p:Color3",["TargetTextChannel"]="p:TextChannel",["TextBox"]="p:TextBox",["TextColor3"]="p:Color3",["TextSize"]="p:number",["TextStrokeColor3"]="p:Color3",["TextStrokeTransparency"]="p:number"}}
C.types["ChatWindowConfiguration"]={parent="TextChatConfigurations",members={["AbsolutePosition"]="p:Vector2",["AbsoluteSize"]="p:Vector2",["BackgroundColor3"]="p:Color3",["BackgroundTransparency"]="p:number",["DeriveNewMessageProperties"]="m:ChatWindowMessageProperties",["Enabled"]="p:boolean",["FontFace"]="p:Font",["HeightScale"]="p:number",["HorizontalAlignment"]="p:EnumHorizontalAlignment",["TextChannelDisplayMode"]="p:EnumTextChannelDisplayMode",["TextColor3"]="p:Color3",["TextSize"]="p:number",["TextStrokeColor3"]="p:Color3",["TextStrokeTransparency"]="p:number",["VerticalAlignment"]="p:EnumVerticalAlignment",["WidthScale"]="p:number"}}
C.types["ChatWindowMessageProperties"]={parent="TextChatMessageProperties",members={["FontFace"]="p:Font",["PrefixTextProperties"]="p:ChatWindowMessageProperties",["TextColor3"]="p:Color3",["TextSize"]="p:number",["TextStrokeColor3"]="p:Color3",["TextStrokeTransparency"]="p:number"}}
C.types["ChorusSoundEffect"]={parent="SoundEffect",members={["Depth"]="p:number",["Mix"]="p:number",["Rate"]="p:number"}}
C.types["ClickDetector"]={parent="Instance",members={["CursorIcon"]="p:ContentId",["CursorIconContent"]="p:Content",["MaxActivationDistance"]="p:number",["MouseClick"]="e:RBXScriptSignal",["MouseHoverEnter"]="e:RBXScriptSignal",["MouseHoverLeave"]="e:RBXScriptSignal",["RightMouseClick"]="e:RBXScriptSignal"}}
C.types["ClientReplicator"]={parent="NetworkReplicator",members={}}
C.types["ClientStorageService"]={parent="Instance",members={}}
C.types["ClimbController"]={parent="ControllerBase",members={["AccelerationTime"]="p:number",["BalanceMaxTorque"]="p:number",["BalanceSpeed"]="p:number",["MoveMaxForce"]="p:number"}}
C.types["Clothing"]={parent="CharacterAppearance",members={["Color3"]="p:Color3"}}
C.types["CloudCRUDService"]={parent="Instance",members={}}
C.types["CloudClientService"]={parent="Instance",members={}}
C.types["CloudExecutionService"]={parent="Instance",members={}}
C.types["CloudLocalizationTable"]={parent="LocalizationTable",members={}}
C.types["Clouds"]={parent="Instance",members={["Color"]="p:Color3",["Cover"]="p:number",["Density"]="p:number",["Enabled"]="p:boolean"}}
C.types["ClusterPacketCache"]={parent="Instance",members={}}
C.types["Collaborator"]={parent="Instance",members={["CFrame"]="p:CFrame",["CollaboratorColor3"]="p:Color3",["CurDocGUID"]="p:string",["CurScriptLineNumber"]="p:number",["IsIdle"]="p:boolean",["Status"]="p:EnumCollaboratorStatus",["UserId"]="p:number",["Username"]="p:string"}}
C.types["CollaboratorsService"]={parent="Instance",members={}}
C.types["CollectionService"]={parent="Instance",members={["AddTag"]="m:nil",["CreateCollection"]="m:CollectionHandle",["GetAllTags"]="m:?",["GetCollection"]="m:?",["GetCollections"]="m:?",["GetInstanceAddedSignal"]="m:?",["GetInstanceRemovedSignal"]="m:?",["GetTagged"]="m:?",["GetTags"]="m:?",["HasTag"]="m:boolean",["RemoveTag"]="m:nil",["TagAdded"]="e:RBXScriptSignal",["TagRemoved"]="e:RBXScriptSignal"}}
C.types["Color3"]={parent=nil,members={["B"]="p:number",["G"]="p:number",["Lerp"]="m:Color3",["R"]="p:number",["ToHSV"]="m:?",["ToHex"]="m:string",["lerp"]="m:Color3"}}
C.types["Color3Value"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["Value"]="p:Color3"}}
C.types["ColorCorrectionEffect"]={parent="PostEffect",members={["Brightness"]="p:number",["ColorLutContent"]="p:Content",["ColorLutIntensity"]="p:number",["Contrast"]="p:number",["Saturation"]="p:number",["TintColor"]="p:Color3"}}
C.types["ColorGradingEffect"]={parent="PostEffect",members={["TonemapperPreset"]="p:EnumTonemapperPreset"}}
C.types["ColorSequence"]={parent=nil,members={["Keypoints"]="p:?"}}
C.types["ColorSequenceKeypoint"]={parent=nil,members={["Time"]="p:number",["Value"]="p:Color3"}}
C.types["CommerceService"]={parent="Instance",members={["GetCommerceProductInfoAsync"]="m:?",["PromptCommerceProductPurchase"]="m:nil",["PromptCommerceProductPurchaseFinished"]="e:RBXScriptSignal",["PromptRealWorldCommerceBrowser"]="m:nil",["UserEligibleForRealWorldCommerceAsync"]="m:boolean"}}
C.types["CompositeValueCurve"]={parent="Instance",members={["CurveType"]="p:EnumCompositeValueCurveType",["GetComponentCurves"]="m:?",["GetValueAtTime"]="m:any"}}
C.types["CompressorSoundEffect"]={parent="SoundEffect",members={["Attack"]="p:number",["GainMakeup"]="p:number",["Ratio"]="p:number",["Release"]="p:number",["SideChain"]="p:Instance",["Threshold"]="p:number"}}
C.types["ComputeFunctionEditingService"]={parent="Instance",members={}}
C.types["ComputeFunctionService"]={parent="Instance",members={}}
C.types["ConeHandleAdornment"]={parent="HandleAdornment",members={["DoubleSided"]="p:boolean",["Height"]="p:number",["Hollow"]="p:boolean",["Radius"]="p:number",["Shading"]="p:EnumAdornShading"}}
C.types["ConfigService"]={parent="Instance",members={["ClearTestingValue"]="m:nil",["GetConfigAsync"]="m:ConfigSnapshot",["GetConfigForPlayerAsync"]="m:ConfigSnapshot",["SetTestingValue"]="m:nil"}}
C.types["ConfigSnapshot"]={parent="Object",members={["Error"]="p:EnumConfigSnapshotErrorState",["GetValue"]="m:any",["GetValueChangedSignal"]="m:RBXScriptSignal",["Outdated"]="p:boolean",["Refresh"]="m:nil",["UpdateAvailable"]="e:RBXScriptSignal"}}
C.types["Configuration"]={parent="Instance",members={}}
C.types["ConfigureServerService"]={parent="Instance",members={}}
C.types["ConnectivityService"]={parent="Instance",members={}}
C.types["Constraint"]={parent="Instance",members={["Active"]="p:boolean",["Attachment0"]="p:Attachment",["Attachment1"]="p:Attachment",["Color"]="p:BrickColor",["Enabled"]="p:boolean",["GetDebugAppliedForce"]="m:Vector3",["GetDebugAppliedTorque"]="m:Vector3",["Visible"]="p:boolean"}}
C.types["Content"]={parent=nil,members={["Object"]="p:Object",["SourceType"]="p:EnumContentSourceType",["Uri"]="p:string"}}
C.types["ContentProvider"]={parent="Instance",members={["AssetFetchFailed"]="e:RBXScriptSignal",["BaseUrl"]="p:string",["GetAssetFetchStatus"]="m:EnumAssetFetchStatus",["GetAssetFetchStatusChangedSignal"]="m:RBXScriptSignal",["ListEncryptedAssets"]="m:?",["Preload"]="m:nil",["PreloadAsync"]="m:nil",["RegisterDefaultEncryptionKey"]="m:nil",["RegisterDefaultSessionKey"]="m:nil",["RegisterEncryptedAsset"]="m:nil",["RegisterSessionEncryptedAsset"]="m:nil",["RequestQueueSize"]="p:number",["UnregisterDefaultEncryptionKey"]="m:nil",["UnregisterEncryptedAsset"]="m:nil"}}
C.types["ContextActionService"]={parent="Instance",members={["BindAction"]="m:?",["BindActionAtPriority"]="m:?",["BindActionToInputTypes"]="m:nil",["BindActivate"]="m:nil",["GetAllBoundActionInfo"]="m:?",["GetBoundActionInfo"]="m:?",["GetButton"]="m:ImageButton",["GetCurrentLocalToolIcon"]="m:string",["LocalToolEquipped"]="e:RBXScriptSignal",["LocalToolUnequipped"]="e:RBXScriptSignal",["SetDescription"]="m:nil",["SetImage"]="m:nil",["SetPosition"]="m:nil",["SetTitle"]="m:nil",["UnbindAction"]="m:nil",["UnbindActivate"]="m:nil",["UnbindAllActions"]="m:nil"}}
C.types["ControlState"]={parent="Instance",members={["AddBoolField"]="m:nil",["AddCFrameField"]="m:nil",["AddInstanceField"]="m:nil",["AddIntField"]="m:nil",["AddNumberField"]="m:nil",["AddUnitVector3Field"]="m:nil",["AddVector2Field"]="m:nil",["AddVector3Field"]="m:nil",["GetChangedState"]="m:?",["GetReplicationWeight"]="m:number",["GetState"]="m:?",["HasField"]="m:boolean",["OnStateChanged"]="e:RBXScriptSignal",["Owner"]="p:Player",["SetField"]="m:nil",["UpdateFields"]="m:nil"}}
C.types["Controller"]={parent="Instance",members={["BindButton"]="m:nil",["ButtonChanged"]="e:RBXScriptSignal",["GetButton"]="m:boolean",["UnbindButton"]="m:nil",["bindButton"]="m:nil",["getButton"]="m:boolean"}}
C.types["ControllerBase"]={parent="Instance",members={["Active"]="p:boolean",["BalanceRigidityEnabled"]="p:boolean",["MoveSpeedFactor"]="p:number"}}
C.types["ControllerManager"]={parent="Instance",members={["ActiveController"]="p:ControllerBase",["BaseMoveSpeed"]="p:number",["BaseTurnSpeed"]="p:number",["ClimbSensor"]="p:ControllerSensor",["FacingDirection"]="p:Vector3",["GroundSensor"]="p:ControllerSensor",["MovingDirection"]="p:Vector3",["RootPart"]="p:BasePart",["UpDirection"]="p:Vector3"}}
C.types["ControllerPartSensor"]={parent="ControllerSensor",members={["GetExtents"]="m:?",["HitFrame"]="p:CFrame",["HitNormal"]="p:Vector3",["LadderSearchHeight"]="p:number",["LadderSearchOffset"]="p:number",["SearchDistance"]="p:number",["SensedMaterial"]="p:EnumMaterial",["SensedPart"]="p:BasePart",["SensorMode"]="p:EnumSensorMode"}}
C.types["ControllerSensor"]={parent="SensorBase",members={}}
C.types["ControllerService"]={parent="Instance",members={}}
C.types["CookiesService"]={parent="Instance",members={}}
C.types["CoreGui"]={parent="BasePlayerGui",members={["Version"]="p:number"}}
C.types["CoreGuiConfiguration"]={parent="Instance",members={["CapturesViewConfiguration"]="p:CapturesViewConfiguration",["PlayerListConfiguration"]="p:PlayerListConfiguration",["SelfViewConfiguration"]="p:SelfViewConfiguration"}}
C.types["CorePackages"]={parent="Instance",members={}}
C.types["CoreScript"]={parent="BaseScript",members={}}
C.types["CoreScriptDebuggingManagerHelper"]={parent="Instance",members={}}
C.types["CoreScriptSyncService"]={parent="Instance",members={}}
C.types["CornerWedgePart"]={parent="BasePart",members={}}
C.types["CreationDBService"]={parent="Instance",members={}}
C.types["CreatorStoreService"]={parent="Instance",members={}}
C.types["CrossDMCommandService"]={parent="Instance",members={}}
C.types["CrossDMScriptChangeListener"]={parent="Instance",members={}}
C.types["CurveAnimation"]={parent="AnimationClip",members={}}
C.types["CustomEvent"]={parent="Instance",members={["GetAttachedReceivers"]="m:?",["ReceiverConnected"]="e:RBXScriptSignal",["ReceiverDisconnected"]="e:RBXScriptSignal",["SetValue"]="m:nil"}}
C.types["CustomEventReceiver"]={parent="Instance",members={["EventConnected"]="e:RBXScriptSignal",["EventDisconnected"]="e:RBXScriptSignal",["GetCurrentValue"]="m:number",["Source"]="p:Instance",["SourceValueChanged"]="e:RBXScriptSignal"}}
C.types["CustomFaceControls"]={parent="FaceControls",members={}}
C.types["CustomLog"]={parent="Instance",members={["Close"]="m:nil",["GetLogPath"]="m:string",["Open"]="m:nil",["WriteAppend"]="m:nil"}}
C.types["CustomSoundEffect"]={parent="SoundEffect",members={}}
C.types["CylinderHandleAdornment"]={parent="HandleAdornment",members={["Angle"]="p:number",["DoubleSided"]="p:boolean",["Height"]="p:number",["InnerRadius"]="p:number",["Radius"]="p:number",["Shading"]="p:EnumAdornShading"}}
C.types["CylinderMesh"]={parent="BevelMesh",members={}}
C.types["CylindricalConstraint"]={parent="SlidingBallConstraint",members={["AngularActuatorType"]="p:EnumActuatorType",["AngularLimitsEnabled"]="p:boolean",["AngularResponsiveness"]="p:number",["AngularRestitution"]="p:number",["AngularSpeed"]="p:number",["AngularVelocity"]="p:number",["CurrentAngle"]="p:number",["InclinationAngle"]="p:number",["LowerAngle"]="p:number",["MotorMaxAngularAcceleration"]="p:number",["MotorMaxTorque"]="p:number",["RotationAxisVisible"]="p:boolean",["ServoMaxTorque"]="p:number",["TargetAngle"]="p:number",["UpperAngle"]="p:number",["WorldRotationAxis"]="p:Vector3"}}
C.types["DataModel"]={parent="ServiceProvider",members={["BindToClose"]="m:nil",["ClientMemoryPressureChanged"]="e:RBXScriptSignal",["CreatorId"]="p:number",["CreatorType"]="p:EnumCreatorType",["GameId"]="p:number",["Genre"]="p:EnumGenre",["GetMessage"]="m:string",["GetRemoteBuildMode"]="m:boolean",["GraphicsQualityChangeRequest"]="e:RBXScriptSignal",["IsGearTypeAllowed"]="m:boolean",["IsLoaded"]="m:boolean",["JobId"]="p:string",["Loaded"]="e:RBXScriptSignal",["MatchmakingType"]="p:EnumMatchmakingType",["PlaceId"]="p:number",["PlaceVersion"]="p:number",["PrivateServerId"]="p:string",["PrivateServerOwnerId"]="p:number",["RunService"]="p:RunService",["SavePlace"]="m:boolean",["ServerLifecycleChanged"]="e:RBXScriptSignal",["ServerLowMemoryWarning"]="e:RBXScriptSignal",["ServerRegion"]="p:string",["ServerRestartScheduled"]="e:RBXScriptSignal",["Workspace"]="p:Workspace"}}
C.types["DataModelChangeLogService"]={parent="Instance",members={}}
C.types["DataModelDiff"]={parent="Object",members={["GetAttributeNames"]="m:?",["GetChangeType"]="m:EnumDataModelChangeType",["GetIdentities"]="m:?",["GetPropertyNames"]="m:?"}}
C.types["DataModelMesh"]={parent="Instance",members={["Offset"]="p:Vector3",["Scale"]="p:Vector3",["VertexColor"]="p:Vector3"}}
C.types["DataModelSession"]={parent="Instance",members={}}
C.types["DataStore"]={parent="GlobalDataStore",members={["GetVersionAsync"]="m:?",["GetVersionAtTimeAsync"]="m:?",["ListKeysAsync"]="m:DataStoreKeyPages",["ListVersionsAsync"]="m:DataStoreVersionPages",["RemoveVersionAsync"]="m:nil"}}
C.types["DataStoreGetOptions"]={parent="Instance",members={["UseCache"]="p:boolean"}}
C.types["DataStoreIncrementOptions"]={parent="Instance",members={["GetMetadata"]="m:?",["SetMetadata"]="m:nil"}}
C.types["DataStoreInfo"]={parent="Instance",members={["CreatedTime"]="p:number",["DataStoreName"]="p:string",["UpdatedTime"]="p:number"}}
C.types["DataStoreKey"]={parent="Instance",members={["KeyName"]="p:string"}}
C.types["DataStoreKeyInfo"]={parent="Instance",members={["CreatedTime"]="p:number",["GetMetadata"]="m:?",["GetUserIds"]="m:?",["UpdatedTime"]="p:number",["Version"]="p:string"}}
C.types["DataStoreKeyPages"]={parent="Pages",members={["Cursor"]="p:string"}}
C.types["DataStoreListingPages"]={parent="Pages",members={["Cursor"]="p:string"}}
C.types["DataStoreObjectVersionInfo"]={parent="Instance",members={["CreatedTime"]="p:number",["IsDeleted"]="p:boolean",["Version"]="p:string"}}
C.types["DataStoreOptions"]={parent="Instance",members={["AllScopes"]="p:boolean",["SetExperimentalFeatures"]="m:nil"}}
C.types["DataStorePages"]={parent="Pages",members={}}
C.types["DataStoreService"]={parent="Instance",members={["GetDataStore"]="m:DataStore",["GetGlobalDataStore"]="m:DataStore",["GetOrderedDataStore"]="m:OrderedDataStore",["GetRequestBudgetForRequestType"]="m:number",["ListDataStoresAsync"]="m:DataStoreListingPages",["SetRateLimitForRequestType"]="m:nil"}}
C.types["DataStoreSetOptions"]={parent="Instance",members={["GetMetadata"]="m:?",["SetMetadata"]="m:nil"}}
C.types["DataStoreVersionPages"]={parent="Pages",members={}}
C.types["DateTime"]={parent=nil,members={["FormatLocalTime"]="m:string",["FormatUniversalTime"]="m:string",["ToIsoDate"]="m:string",["ToLocalTime"]="m:?",["ToUniversalTime"]="m:?",["UnixTimestamp"]="p:number",["UnixTimestampMillis"]="p:number"}}
C.types["Debris"]={parent="Instance",members={["AddItem"]="m:nil",["addItem"]="m:nil"}}
C.types["DebugSettings"]={parent="Instance",members={}}
C.types["DebuggablePluginWatcher"]={parent="Instance",members={}}
C.types["DebuggerBreakpoint"]={parent="Instance",members={["Condition"]="p:string",["ContinueExecution"]="p:boolean",["IsEnabled"]="p:boolean",["Line"]="p:number",["LogExpression"]="p:string",["isContextDependentBreakpoint"]="p:boolean"}}
C.types["DebuggerConnection"]={parent="Instance",members={}}
C.types["DebuggerConnectionManager"]={parent="Instance",members={}}
C.types["DebuggerLuaResponse"]={parent="Instance",members={}}
C.types["DebuggerManager"]={parent="Instance",members={["AddDebugger"]="m:Instance",["DebuggerAdded"]="e:RBXScriptSignal",["DebuggerRemoved"]="e:RBXScriptSignal",["DebuggingEnabled"]="p:boolean",["GetDebuggers"]="m:?",["Resume"]="m:nil",["StepIn"]="m:nil",["StepOut"]="m:nil",["StepOver"]="m:nil"}}
C.types["DebuggerUIService"]={parent="Instance",members={}}
C.types["DebuggerVariable"]={parent="Instance",members={}}
C.types["DebuggerWatch"]={parent="Instance",members={["Expression"]="p:string"}}
C.types["Decal"]={parent="FaceInstance",members={["AutoLocalize"]="p:boolean",["Color3"]="p:Color3",["ColorMap"]="p:ContentId",["ColorMapContent"]="p:Content",["EmissiveMaskContent"]="p:Content",["EmissiveStrength"]="p:number",["EmissiveTint"]="p:Color3",["LocalTransparencyModifier"]="p:number",["MetalnessMap"]="p:ContentId",["MetalnessMapContent"]="p:Content",["NormalMap"]="p:ContentId",["NormalMapContent"]="p:Content",["ResampleMode"]="p:EnumResamplerMode",["Rotation"]="p:number",["RoughnessMap"]="p:ContentId",["RoughnessMapContent"]="p:Content",["Texture"]="p:ContentId",["TextureContent"]="p:Content",["Transparency"]="p:number",["UVOffset"]="p:Vector2",["UVScale"]="p:Vector2",["ZIndex"]="p:number"}}
C.types["DeferredAssetManagerService"]={parent="Instance",members={}}
C.types["DepthOfFieldEffect"]={parent="PostEffect",members={["FarIntensity"]="p:number",["FocusDistance"]="p:number",["InFocusRadius"]="p:number",["NearIntensity"]="p:number"}}
C.types["DesignFoundationsService"]={parent="Instance",members={}}
C.types["DeviceDisplayService"]={parent="Instance",members={}}
C.types["DeviceIdService"]={parent="Instance",members={}}
C.types["Dialog"]={parent="Instance",members={["BehaviorType"]="p:EnumDialogBehaviorType",["ConversationDistance"]="p:number",["DialogChoiceSelected"]="e:RBXScriptSignal",["GetCurrentPlayers"]="m:?",["GoodbyeChoiceActive"]="p:boolean",["GoodbyeDialog"]="p:string",["InUse"]="p:boolean",["InitialPrompt"]="p:string",["Purpose"]="p:EnumDialogPurpose",["Tone"]="p:EnumDialogTone",["TriggerDistance"]="p:number",["TriggerOffset"]="p:Vector3"}}
C.types["DialogChoice"]={parent="Instance",members={["GoodbyeChoiceActive"]="p:boolean",["GoodbyeDialog"]="p:string",["ResponseDialog"]="p:string",["UserDialog"]="p:string"}}
C.types["DigitsRigDescription"]={parent="Instance",members={["GetFingerControl"]="m:Vector3",["GetFingerTip"]="m:Vector3",["Index1"]="p:Instance",["Index1TposeAdjustment"]="p:CFrame",["Index2"]="p:Instance",["Index2TposeAdjustment"]="p:CFrame",["Index3"]="p:Instance",["Index3TposeAdjustment"]="p:CFrame",["IndexRange"]="p:Vector3",["IndexSize"]="p:number",["Middle1"]="p:Instance",["Middle1TposeAdjustment"]="p:CFrame",["Middle2"]="p:Instance",["Middle2TposeAdjustment"]="p:CFrame",["Middle3"]="p:Instance",["Middle3TposeAdjustment"]="p:CFrame",["MiddleRange"]="p:Vector3",["MiddleSize"]="p:number",["Pinky1"]="p:Instance",["Pinky1TposeAdjustment"]="p:CFrame",["Pinky2"]="p:Instance",["Pinky2TposeAdjustment"]="p:CFrame",["Pinky3"]="p:Instance",["Pinky3TposeAdjustment"]="p:CFrame",["PinkyRange"]="p:Vector3",["PinkySize"]="p:number",["Ring1"]="p:Instance",["Ring1TposeAdjustment"]="p:CFrame",["Ring2"]="p:Instance",["Ring2TposeAdjustment"]="p:CFrame",["Ring3"]="p:Instance",["Ring3TposeAdjustment"]="p:CFrame",["RingRange"]="p:Vector3",["RingSize"]="p:number",["SetFingerControl"]="m:nil",["SetFingerTip"]="m:nil",["SetJoint"]="m:nil",["Side"]="p:EnumDigitsRigDescriptionSide",["Thumb1"]="p:Instance",["Thumb1TposeAdjustment"]="p:CFrame",["Thumb2"]="p:Instance",["Thumb2TposeAdjustment"]="p:CFrame",["Thumb3"]="p:Instance",["Thumb3TposeAdjustment"]="p:CFrame",["ThumbRange"]="p:Vector3",["ThumbSize"]="p:number"}}
C.types["DisplayWakeLock"]={parent="Instance",members={}}
C.types["DistortionSoundEffect"]={parent="SoundEffect",members={["Level"]="p:number"}}
C.types["DockWidgetPluginGui"]={parent="PluginGui",members={["HostWidgetWasRestored"]="p:boolean"}}
C.types["DockWidgetPluginGuiInfo"]={parent=nil,members={["FloatingXSize"]="p:number",["FloatingYSize"]="p:number",["InitialEnabled"]="p:boolean",["InitialEnabledShouldOverrideRestore"]="p:boolean",["MinHeight"]="p:number",["MinWidth"]="p:number"}}
C.types["DoubleConstrainedValue"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["ConstrainedValue"]="p:number",["MaxValue"]="p:number",["MinValue"]="p:number",["Value"]="p:number"}}
C.types["DraftsService"]={parent="Instance",members={}}
C.types["DragDetector"]={parent="ClickDetector",members={["ActivatedCursorIcon"]="p:ContentId",["ActivatedCursorIconContent"]="p:Content",["AddConstraintFunction"]="m:RBXScriptConnection",["ApplyAtCenterOfMass"]="p:boolean",["Axis"]="p:Vector3",["DragContinue"]="e:RBXScriptSignal",["DragContinueReplicate"]="e:RBXScriptSignal",["DragEnd"]="e:RBXScriptSignal",["DragEndReplicate"]="e:RBXScriptSignal",["DragFrame"]="p:CFrame",["DragStart"]="e:RBXScriptSignal",["DragStartReplicate"]="e:RBXScriptSignal",["DragStyle"]="p:EnumDragDetectorDragStyle",["Enabled"]="p:boolean",["GamepadModeSwitchKeyCode"]="p:EnumKeyCode",["GetReferenceFrame"]="m:CFrame",["KeyboardModeSwitchKeyCode"]="p:EnumKeyCode",["MaxDragAngle"]="p:number",["MaxDragTranslation"]="p:Vector3",["MaxForce"]="p:number",["MaxTorque"]="p:number",["MinDragAngle"]="p:number",["MinDragTranslation"]="p:Vector3",["Orientation"]="p:Vector3",["PermissionPolicy"]="p:EnumDragDetectorPermissionPolicy",["ReferenceInstance"]="p:Instance",["ResponseStyle"]="p:EnumDragDetectorResponseStyle",["Responsiveness"]="p:number",["RestartDrag"]="m:nil",["RestartPhysicalDragReplicate"]="e:RBXScriptSignal",["RunLocally"]="p:boolean",["SecondaryAxis"]="p:Vector3",["SetDragStyleFunction"]="m:nil",["SetPermissionPolicyFunction"]="m:nil",["TrackballRadialPullFactor"]="p:number",["TrackballRollFactor"]="p:number",["VRSwitchKeyCode"]="p:EnumKeyCode",["WorldAxis"]="p:Vector3",["WorldSecondaryAxis"]="p:Vector3"}}
C.types["Dragger"]={parent="Instance",members={["AxisRotate"]="m:nil",["MouseDown"]="m:nil",["MouseMove"]="m:nil",["MouseUp"]="m:nil"}}
C.types["DraggerService"]={parent="Instance",members={["AlignDraggedObjects"]="p:boolean",["AngleSnapEnabled"]="p:boolean",["AngleSnapIncrement"]="p:number",["AnimateHover"]="p:boolean",["CollisionsEnabled"]="p:boolean",["DraggerCoordinateSpace"]="p:EnumDraggerCoordinateSpace",["DraggerMovementMode"]="p:EnumDraggerMovementMode",["GeometrySnapColor"]="p:Color3",["HoverAnimateFrequency"]="p:number",["HoverThickness"]="p:number",["JointsEnabled"]="p:boolean",["LinearSnapEnabled"]="p:boolean",["LinearSnapIncrement"]="p:number",["ShowHover"]="p:boolean",["ShowPivotIndicator"]="p:boolean"}}
C.types["DynamicRotate"]={parent="JointInstance",members={["BaseAngle"]="p:number"}}
C.types["EchoSoundEffect"]={parent="SoundEffect",members={["Delay"]="p:number",["DryLevel"]="p:number",["Feedback"]="p:number",["WetLevel"]="p:number"}}
C.types["EditableImage"]={parent="Object",members={["Destroy"]="m:nil",["DrawCircle"]="m:nil",["DrawImage"]="m:nil",["DrawImageProjected"]="m:nil",["DrawImageTransformed"]="m:nil",["DrawLine"]="m:nil",["DrawRectangle"]="m:nil",["ReadPixelsBuffer"]="m:buffer",["SampleImageProjected"]="m:nil",["Size"]="p:Vector2",["WritePixelsBuffer"]="m:nil"}}
C.types["EditableMesh"]={parent="Object",members={["AddBone"]="m:number",["AddColor"]="m:number",["AddFace"]="m:number",["AddNormal"]="m:number",["AddTriangle"]="m:number",["AddUV"]="m:number",["AddVertex"]="m:number",["BatchAdd"]="m:?",["BatchGetFaceAttributes"]="m:?",["BatchGetValues"]="m:?",["BatchGetVertexAttributes"]="m:?",["BatchGetVertexFaceAttributes"]="m:?",["BatchRemove"]="m:nil",["BatchSetFaceAttributes"]="m:nil",["BatchSetValues"]="m:nil",["BatchSetVertexFaceAttributes"]="m:nil",["Clear"]="m:nil",["Destroy"]="m:nil",["FindClosestPointOnSurface"]="m:?",["FindClosestVertex"]="m:number",["FindVerticesWithinSphere"]="m:?",["FixedSize"]="p:boolean",["GetAdjacentFaces"]="m:?",["GetAdjacentVertices"]="m:?",["GetBoneByName"]="m:number",["GetBoneCFrame"]="m:CFrame",["GetBoneIsVirtual"]="m:boolean",["GetBoneName"]="m:string",["GetBoneParent"]="m:number",["GetBones"]="m:?",["GetCenter"]="m:Vector3",["GetColor"]="m:Color3",["GetColorAlpha"]="m:number",["GetColors"]="m:?",["GetFaceColors"]="m:?",["GetFaceNormals"]="m:?",["GetFaceUVs"]="m:?",["GetFaceVertices"]="m:?",["GetFaces"]="m:?",["GetFacesWithAttribute"]="m:?",["GetFacesWithColor"]="m:?",["GetFacesWithNormal"]="m:?",["GetFacesWithUV"]="m:?",["GetFacsCorrectivePose"]="m:?",["GetFacsCorrectivePoses"]="m:?",["GetFacsPose"]="m:?",["GetFacsPoses"]="m:?",["GetNormal"]="m:Vector3",["GetNormals"]="m:?",["GetPosition"]="m:Vector3",["GetSize"]="m:Vector3",["GetUV"]="m:Vector2",["GetUVs"]="m:?",["GetVertexBoneWeights"]="m:?",["GetVertexBones"]="m:?",["GetVertexColors"]="m:?",["GetVertexFaceColor"]="m:number",["GetVertexFaceNormal"]="m:number",["GetVertexFaceUV"]="m:number",["GetVertexFaces"]="m:?",["GetVertexNormals"]="m:?",["GetVertexUVs"]="m:?",["GetVertices"]="m:?",["GetVerticesWithAttribute"]="m:?",["GetVerticesWithColor"]="m:?",["GetVerticesWithNormal"]="m:?",["GetVerticesWithUV"]="m:?",["IdDebugString"]="m:string",["MergeVertices"]="m:?",["RaycastLocal"]="m:?",["RemoveBone"]="m:nil",["RemoveFace"]="m:nil",["RemoveUnused"]="m:?",["ResetNormal"]="m:nil",["SetBoneCFrame"]="m:nil",["SetBoneIsVirtual"]="m:nil",["SetBoneName"]="m:nil",["SetBoneParent"]="m:nil",["SetColor"]="m:nil",["SetColorAlpha"]="m:nil",["SetFaceColors"]="m:nil",["SetFaceNormals"]="m:nil",["SetFaceUVs"]="m:nil",["SetFaceVertices"]="m:nil",["SetFacsBonePose"]="m:nil",["SetFacsCorrectivePose"]="m:nil",["SetFacsPose"]="m:nil",["SetNormal"]="m:nil",["SetPosition"]="m:nil",["SetUV"]="m:nil",["SetVertexBoneWeights"]="m:nil",["SetVertexBones"]="m:nil",["SetVertexFaceColor"]="m:nil",["SetVertexFaceNormal"]="m:nil",["SetVertexFaceUV"]="m:nil",["Triangulate"]="m:nil"}}
C.types["EditableService"]={parent="Instance",members={}}
C.types["EditorSourceService"]={parent="Instance",members={}}
C.types["EncodingService"]={parent="Instance",members={["Base64Decode"]="m:buffer",["Base64Encode"]="m:buffer",["CompressBuffer"]="m:buffer",["ComputeBufferHash"]="m:buffer",["ComputeStringHash"]="m:string",["DecompressBuffer"]="m:buffer",["GetDecompressedBufferSize"]="m:number"}}
C.types["EqualizerSoundEffect"]={parent="SoundEffect",members={["HighGain"]="p:number",["LowGain"]="p:number",["MidGain"]="p:number"}}
C.types["EulerRotationCurve"]={parent="Instance",members={["GetAnglesAtTime"]="m:?",["GetRotationAtTime"]="m:CFrame",["RotationOrder"]="p:EnumRotationOrder",["X"]="m:FloatCurve",["Y"]="m:FloatCurve",["Z"]="m:FloatCurve"}}
C.types["EventIngestService"]={parent="Instance",members={}}
C.types["ExampleV2Service"]={parent="Instance",members={}}
C.types["ExecutedRemoteCommand"]={parent="Object",members={["ReceivedUpdate"]="e:RBXScriptSignal",["RunMoreCode"]="m:nil",["SendUpdate"]="m:nil",["Stop"]="m:nil"}}
C.types["ExperienceAuthService"]={parent="Instance",members={}}
C.types["ExperienceInviteOptions"]={parent="Instance",members={["InviteMessageId"]="p:string",["InviteUser"]="p:number",["LaunchData"]="p:string",["PromptMessage"]="p:string"}}
C.types["ExperienceNotificationService"]={parent="Instance",members={["CanPromptOptInAsync"]="m:boolean",["OptInPromptClosed"]="e:RBXScriptSignal",["PromptOptIn"]="m:nil"}}
C.types["ExperienceService"]={parent="Instance",members={}}
C.types["ExperienceStateCaptureService"]={parent="Instance",members={}}
C.types["ExperienceStateRecordingService"]={parent="Instance",members={}}
C.types["ExplorerFilter"]={parent="Instance",members={}}
C.types["ExplorerFilterAutocompleter"]={parent="Instance",members={}}
C.types["ExplorerServiceVisibilityService"]={parent="Instance",members={["GetServiceVisibility"]="m:boolean"}}
C.types["Explosion"]={parent="Instance",members={["BlastPressure"]="p:number",["BlastRadius"]="p:number",["DestroyJointRadiusPercent"]="p:number",["ExplosionType"]="p:EnumExplosionType",["Hit"]="e:RBXScriptSignal",["LocalTransparencyModifier"]="p:number",["Position"]="p:Vector3",["TimeScale"]="p:number",["Visible"]="p:boolean"}}
C.types["ExternalIdentityService"]={parent="Instance",members={}}
C.types["FaceAnimatorService"]={parent="Instance",members={}}
C.types["FaceControls"]={parent="Instance",members={["ChinRaiser"]="p:number",["ChinRaiserUpperLip"]="p:number",["Corrugator"]="p:number",["EyesLookDown"]="p:number",["EyesLookLeft"]="p:number",["EyesLookRight"]="p:number",["EyesLookUp"]="p:number",["FlatPucker"]="p:number",["Funneler"]="p:number",["JawDrop"]="p:number",["JawLeft"]="p:number",["JawRight"]="p:number",["LeftBrowLowerer"]="p:number",["LeftCheekPuff"]="p:number",["LeftCheekRaiser"]="p:number",["LeftDimpler"]="p:number",["LeftEyeClosed"]="p:number",["LeftEyeUpperLidRaiser"]="p:number",["LeftInnerBrowRaiser"]="p:number",["LeftLipCornerDown"]="p:number",["LeftLipCornerPuller"]="p:number",["LeftLipStretcher"]="p:number",["LeftLowerLipDepressor"]="p:number",["LeftNoseWrinkler"]="p:number",["LeftOuterBrowRaiser"]="p:number",["LeftUpperLipRaiser"]="p:number",["LipPresser"]="p:number",["LipsTogether"]="p:number",["LowerLipSuck"]="p:number",["MouthLeft"]="p:number",["MouthRight"]="p:number",["Pucker"]="p:number",["RightBrowLowerer"]="p:number",["RightCheekPuff"]="p:number",["RightCheekRaiser"]="p:number",["RightDimpler"]="p:number",["RightEyeClosed"]="p:number",["RightEyeUpperLidRaiser"]="p:number",["RightInnerBrowRaiser"]="p:number",["RightLipCornerDown"]="p:number",["RightLipCornerPuller"]="p:number",["RightLipStretcher"]="p:number",["RightLowerLipDepressor"]="p:number",["RightNoseWrinkler"]="p:number",["RightOuterBrowRaiser"]="p:number",["RightUpperLipRaiser"]="p:number",["TongueDown"]="p:number",["TongueOut"]="p:number",["TongueUp"]="p:number",["UpperLipSuck"]="p:number"}}
C.types["FaceInstance"]={parent="Instance",members={["Face"]="p:EnumNormalId"}}
C.types["Faces"]={parent=nil,members={["Back"]="p:boolean",["Bottom"]="p:boolean",["Front"]="p:boolean",["Left"]="p:boolean",["Right"]="p:boolean",["Top"]="p:boolean"}}
C.types["FacialAgeEstimationService"]={parent="Instance",members={}}
C.types["FacialAnimationRecordingService"]={parent="Instance",members={}}
C.types["FacialAnimationStreamingServiceStats"]={parent="Instance",members={}}
C.types["FacialAnimationStreamingServiceV2"]={parent="Instance",members={}}
C.types["FacialAnimationStreamingSubsessionStats"]={parent="Instance",members={}}
C.types["FacsImportData"]={parent="BaseImportData",members={}}
C.types["Feature"]={parent="Instance",members={["FaceId"]="p:EnumNormalId",["InOut"]="p:EnumInOut",["LeftRight"]="p:EnumLeftRight",["TopBottom"]="p:EnumTopBottom"}}
C.types["FeatureMatchingService"]={parent="Instance",members={["CreateSearchParams"]="m:FeatureSearchParams",["CreateTable"]="m:FeatureMatchingTable",["Load"]="m:FeatureMatchingSession",["LoadAsync"]="m:FeatureMatchingSession"}}
C.types["FeatureMatchingSession"]={parent="Object",members={["GetChannels"]="m:?",["GetDimensionCount"]="m:number",["GetFeatureRow"]="m:buffer",["GetFeatureRows"]="m:?",["GetMetadataRow"]="m:?",["GetRowCount"]="m:number",["GetSchemaName"]="m:string",["GetTagColumns"]="m:?",["Search"]="m:?",["SearchBatch"]="m:?",["StandardizeQuery"]="m:buffer"}}
C.types["FeatureMatchingTable"]={parent="Instance",members={["GetSchema"]="m:?",["SchemaName"]="p:string"}}
C.types["FeatureRestrictionManager"]={parent="Instance",members={}}
C.types["FeatureSearchParams"]={parent="Object",members={["AnchorCostScale"]="p:number",["AnchorIgnoresTagFilters"]="p:boolean",["AnchorRow"]="p:number",["GetChannelWeights"]="m:?",["GetCostBiases"]="m:?",["GetFilters"]="m:?",["GetReturnedFields"]="m:?",["MaxDistance"]="p:number",["MaxResults"]="p:number",["NormalizationKey"]="p:number",["ReturnChannelCosts"]="p:boolean",["SelectionMode"]="p:EnumFeatureSelectionMode",["SelectionSeed"]="p:number",["SelectionTemperature"]="p:number",["SetChannelWeights"]="m:nil",["SetCostBiases"]="m:nil",["SetFilters"]="m:nil",["SetReturnedFields"]="m:nil"}}
C.types["File"]={parent="Instance",members={}}
C.types["FileManagerService"]={parent="Instance",members={}}
C.types["FileMesh"]={parent="DataModelMesh",members={["MeshContent"]="p:Content",["MeshId"]="p:ContentId",["TextureContent"]="p:Content",["TextureId"]="p:ContentId"}}
C.types["FilePickerService"]={parent="Instance",members={}}
C.types["FileSyncReplicationService"]={parent="Instance",members={}}
C.types["Fire"]={parent="Instance",members={["Color"]="p:Color3",["Enabled"]="p:boolean",["Heat"]="p:number",["LocalTransparencyModifier"]="p:number",["SecondaryColor"]="p:Color3",["Size"]="p:number",["TimeScale"]="p:number"}}
C.types["Flag"]={parent="Tool",members={["TeamColor"]="p:BrickColor"}}
C.types["FlagStand"]={parent="Part",members={["FlagCaptured"]="e:RBXScriptSignal",["TeamColor"]="p:BrickColor"}}
C.types["FlagStandService"]={parent="Instance",members={}}
C.types["FlangeSoundEffect"]={parent="SoundEffect",members={["Depth"]="p:number",["Mix"]="p:number",["Rate"]="p:number"}}
C.types["FloatCurve"]={parent="Instance",members={["GetKeyAtIndex"]="m:FloatCurveKey",["GetKeyIndicesAtTime"]="m:?",["GetKeys"]="m:?",["GetValueAtTime"]="m:number",["InsertKey"]="m:?",["Length"]="p:number",["RemoveKeyAtIndex"]="m:number",["SetKeys"]="m:number"}}
C.types["FloatCurveKey"]={parent=nil,members={["Interpolation"]="p:EnumKeyInterpolationMode",["LeftTangent"]="p:number",["RightTangent"]="p:number",["Time"]="p:number",["Value"]="p:number"}}
C.types["FloorWire"]={parent="GuiBase3d",members={["CycleOffset"]="p:number",["From"]="p:BasePart",["StudsBetweenTextures"]="p:number",["Texture"]="p:ContentId",["TextureSize"]="p:Vector2",["To"]="p:BasePart",["Velocity"]="p:number",["WireRadius"]="p:number"}}
C.types["FluidForceSensor"]={parent="SensorBase",members={["BuoyancyForce"]="p:Vector3",["BuoyancyTorque"]="p:Vector3",["CenterOfPressure"]="p:Vector3",["EvaluateAsync"]="m:?",["Force"]="p:Vector3",["Torque"]="p:Vector3"}}
C.types["FlyweightService"]={parent="Instance",members={}}
C.types["Folder"]={parent="Instance",members={["ExplorerIconContent"]="p:Content",["IconTint"]="p:Color3"}}
C.types["FollowRotationBoneBehavior"]={parent="Instance",members={["CounterRotate"]="p:boolean",["Driver"]="p:Instance",["Weight"]="p:number"}}
C.types["FollowTwistBoneBehavior"]={parent="Instance",members={["Axis"]="p:EnumAxis",["AxisMode"]="p:EnumFollowTwistBoneAxisMode",["CounterRotate"]="p:boolean",["Driver"]="p:Instance",["EndBone"]="p:Instance",["StartBone"]="p:Instance",["Weight"]="p:number"}}
C.types["Font"]={parent=nil,members={["Bold"]="p:boolean",["Family"]="p:string",["Style"]="p:EnumFontStyle",["Weight"]="p:EnumFontWeight"}}
C.types["ForceField"]={parent="Instance",members={["Visible"]="p:boolean"}}
C.types["FormFactorPart"]={parent="BasePart",members={}}
C.types["Frame"]={parent="GuiObject",members={["Style"]="p:EnumFrameStyle"}}
C.types["FriendPages"]={parent="Pages",members={}}
C.types["FriendService"]={parent="Instance",members={}}
C.types["FriendsCallingInstance"]={parent="Instance",members={}}
C.types["FriendsCallingParticipant"]={parent="Instance",members={}}
C.types["FriendsCallingService"]={parent="Instance",members={}}
C.types["FunctionalTest"]={parent="Instance",members={["Description"]="p:string",["Error"]="m:nil",["Failed"]="m:nil",["Pass"]="m:nil",["Passed"]="m:nil",["Warn"]="m:nil"}}
C.types["GameDownloaderService"]={parent="Instance",members={}}
C.types["GamePassService"]={parent="Instance",members={["PlayerHasPass"]="m:boolean"}}
C.types["GameSettings"]={parent="Instance",members={}}
C.types["GamepadService"]={parent="Instance",members={["DisableGamepadCursor"]="m:nil",["EnableGamepadCursor"]="m:nil",["GamepadCursorEnabled"]="p:boolean"}}
C.types["GeneratedFolder"]={parent="Folder",members={["SetPrimaryPart"]="m:nil"}}
C.types["GenerationService"]={parent="Instance",members={["ConnectAsync"]="m:?",["DisconnectAsync"]="m:boolean",["GenerateMeshAsync"]="m:?",["GenerateModelAsync"]="m:?",["GetGenerationBalanceAsync"]="m:string",["GetGenerationDetailsAsync"]="m:string",["GetGenerationModelSchemaAsync"]="m:string",["GetModelGenerationStatus"]="m:?",["GetVideoGenSessionAsync"]="m:?",["GetVideoGenTriggersAsync"]="m:?",["ListGenerationModelsAsync"]="m:string",["LoadGeneratedMeshAsync"]="m:MeshPart",["LoadModelGenerationResultAsync"]="m:Instance",["SegmentMeshAsync"]="m:?",["StartModelGenerationAsync"]="m:string",["StartVideoGenSessionAsync"]="m:boolean",["UpdateVideoGenSessionPromptAsync"]="m:boolean",["UpdateVideoGenSessionTriggersAsync"]="m:boolean"}}
C.types["GenericChallengeService"]={parent="Instance",members={}}
C.types["GenericSettings"]={parent="ServiceProvider",members={}}
C.types["Geometry"]={parent="Instance",members={}}
C.types["GeometryService"]={parent="Instance",members={["BakeToMeshAsync"]="m:MeshPart",["CalculateConstraintsToPreserve"]="m:?",["CreateBasicMeshPart"]="m:MeshPart",["FragmentAsync"]="m:?",["GenerateFragmentSites"]="m:?",["IntersectAsync"]="m:?",["NegateAsync"]="m:?",["SeparateAsync"]="m:?",["SplitApartAsync"]="m:?",["SubtractAsync"]="m:?",["SweepPartAsync"]="m:MeshPart",["UnionAsync"]="m:?"}}
C.types["GetTextBoundsParams"]={parent="Instance",members={["Font"]="p:Font",["RichText"]="p:boolean",["Size"]="p:number",["Text"]="p:string",["Width"]="p:number"}}
C.types["GlobalDataStore"]={parent="Instance",members={["BatchGetAsync"]="m:?",["GetAsync"]="m:?",["IncrementAsync"]="m:?",["OnUpdate"]="m:RBXScriptConnection",["RemoveAsync"]="m:?",["SetAsync"]="m:string",["UpdateAsync"]="m:?"}}
C.types["GlobalSettings"]={parent="GenericSettings",members={["Diagnostics"]="p:DebugSettings",["Game"]="p:GameSettings",["GetFFlag"]="m:boolean",["GetFVariable"]="m:string",["Lua"]="p:LuaSettings",["Network"]="p:NetworkSettings",["Physics"]="p:PhysicsSettings",["Rendering"]="p:RenderSettings",["Studio"]="p:Studio"}}
C.types["Glue"]={parent="JointInstance",members={["F0"]="p:Vector3",["F1"]="p:Vector3",["F2"]="p:Vector3",["F3"]="p:Vector3"}}
C.types["GongService"]={parent="Instance",members={}}
C.types["GroundController"]={parent="ControllerBase",members={["AccelerationLean"]="p:number",["AccelerationTime"]="p:number",["BalanceMaxTorque"]="p:number",["BalanceSpeed"]="p:number",["DecelerationTime"]="p:number",["Friction"]="p:number",["FrictionWeight"]="p:number",["GroundOffset"]="p:number",["StandForce"]="p:number",["StandSpeed"]="p:number",["TurnSpeedFactor"]="p:number"}}
C.types["GroupImportData"]={parent="BaseImportData",members={["Anchored"]="p:boolean",["ImportAsModelAsset"]="p:boolean",["InsertInWorkspace"]="p:boolean"}}
C.types["GroupService"]={parent="Instance",members={["GetAlliesAsync"]="m:StandardPages",["GetEnemiesAsync"]="m:StandardPages",["GetGroupInfoAsync"]="m:any",["GetGroupsAsync"]="m:?",["GetRolesInGroupAsync"]="m:any",["PromptJoinAsync"]="m:EnumGroupMembershipStatus"}}
C.types["GuiBase"]={parent="Instance",members={}}
C.types["GuiBase2d"]={parent="GuiBase",members={["AbsolutePosition"]="p:Vector2",["AbsoluteRotation"]="p:number",["AbsoluteSize"]="p:Vector2",["AutoLocalize"]="p:boolean",["RootLocalizationTable"]="p:LocalizationTable",["SelectionBehaviorDown"]="p:EnumSelectionBehavior",["SelectionBehaviorLeft"]="p:EnumSelectionBehavior",["SelectionBehaviorRight"]="p:EnumSelectionBehavior",["SelectionBehaviorUp"]="p:EnumSelectionBehavior",["SelectionChanged"]="e:RBXScriptSignal",["SelectionGroup"]="p:boolean"}}
C.types["GuiBase3d"]={parent="GuiBase",members={["Color3"]="p:Color3",["Transparency"]="p:number",["Visible"]="p:boolean"}}
C.types["GuiButton"]={parent="GuiObject",members={["Activated"]="e:RBXScriptSignal",["AutoButtonColor"]="p:boolean",["HoverHapticEffect"]="p:HapticEffect",["Modal"]="p:boolean",["MouseButton1Click"]="e:RBXScriptSignal",["MouseButton1Down"]="e:RBXScriptSignal",["MouseButton1Up"]="e:RBXScriptSignal",["MouseButton2Click"]="e:RBXScriptSignal",["MouseButton2Down"]="e:RBXScriptSignal",["MouseButton2Up"]="e:RBXScriptSignal",["PressHapticEffect"]="p:HapticEffect",["SecondaryActivated"]="e:RBXScriptSignal",["Selected"]="p:boolean",["Style"]="p:EnumButtonStyle"}}
C.types["GuiLabel"]={parent="GuiObject",members={}}
C.types["GuiMain"]={parent="ScreenGui",members={}}
C.types["GuiObject"]={parent="GuiBase2d",members={["Active"]="p:boolean",["AnchorPoint"]="p:Vector2",["AutomaticSize"]="p:EnumAutomaticSize",["BackgroundColor3"]="p:Color3",["BackgroundTransparency"]="p:number",["BorderColor3"]="p:Color3",["BorderMode"]="p:EnumBorderMode",["BorderSizePixel"]="p:number",["ClipsDescendants"]="p:boolean",["GuiState"]="p:EnumGuiState",["InputBegan"]="e:RBXScriptSignal",["InputChanged"]="e:RBXScriptSignal",["InputEnded"]="e:RBXScriptSignal",["InputSink"]="p:EnumInputSink",["Interactable"]="p:boolean",["LayoutOrder"]="p:number",["MouseEnter"]="e:RBXScriptSignal",["MouseLeave"]="e:RBXScriptSignal",["MouseMoved"]="e:RBXScriptSignal",["MouseWheelBackward"]="e:RBXScriptSignal",["MouseWheelForward"]="e:RBXScriptSignal",["NextSelectionDown"]="p:GuiObject",["NextSelectionLeft"]="p:GuiObject",["NextSelectionRight"]="p:GuiObject",["NextSelectionUp"]="p:GuiObject",["Position"]="p:UDim2",["Rotation"]="p:number",["Selectable"]="p:boolean",["SelectionGained"]="e:RBXScriptSignal",["SelectionImageObject"]="p:GuiObject",["SelectionLost"]="e:RBXScriptSignal",["SelectionOrder"]="p:number",["Size"]="p:UDim2",["SizeConstraint"]="p:EnumSizeConstraint",["TouchLongPress"]="e:RBXScriptSignal",["TouchPan"]="e:RBXScriptSignal",["TouchPinch"]="e:RBXScriptSignal",["TouchRotate"]="e:RBXScriptSignal",["TouchSwipe"]="e:RBXScriptSignal",["TouchTap"]="e:RBXScriptSignal",["TweenPosition"]="m:boolean",["TweenSize"]="m:boolean",["TweenSizeAndPosition"]="m:boolean",["Visible"]="p:boolean",["ZIndex"]="p:number"}}
C.types["GuiService"]={parent="Instance",members={["AddSelectionParent"]="m:nil",["AddSelectionTuple"]="m:nil",["AutoSelectGuiEnabled"]="p:boolean",["CloseInspectMenu"]="m:nil",["CoreGuiNavigationEnabled"]="p:boolean",["DismissNotification"]="m:boolean",["GetEmotesMenuOpen"]="m:boolean",["GetGameplayPausedNotificationEnabled"]="m:boolean",["GetGuiInset"]="m:?",["GetInsetArea"]="m:Rect",["GetInspectMenuEnabled"]="m:boolean",["GuiNavigationEnabled"]="p:boolean",["InspectPlayerFromHumanoidDescription"]="m:nil",["InspectPlayerFromUserId"]="m:nil",["IsTenFootInterface"]="m:boolean",["MenuClosed"]="e:RBXScriptSignal",["MenuIsOpen"]="p:boolean",["MenuOpened"]="e:RBXScriptSignal",["PreferredTextSize"]="p:EnumPreferredTextSize",["PreferredTransparency"]="p:number",["ReducedMotionEnabled"]="p:boolean",["RemoveSelectionGroup"]="m:nil",["Select"]="m:nil",["SelectedObject"]="p:GuiObject",["SendNotification"]="m:string",["SetEmotesMenuOpen"]="m:nil",["SetGameplayPausedNotificationEnabled"]="m:nil",["SetInspectMenuEnabled"]="m:nil",["TopbarInset"]="p:Rect",["TouchControlsEnabled"]="p:boolean",["ViewportDisplaySize"]="p:EnumDisplaySize"}}
C.types["GuidRegistryService"]={parent="Instance",members={}}
C.types["HSRDataContentProvider"]={parent="CacheableContentProvider",members={}}
C.types["HandleAdornment"]={parent="PVAdornment",members={["AdornCullingMode"]="p:EnumAdornCullingMode",["AlwaysOnTop"]="p:boolean",["CFrame"]="p:CFrame",["MouseButton1Down"]="e:RBXScriptSignal",["MouseButton1Up"]="e:RBXScriptSignal",["MouseEnter"]="e:RBXScriptSignal",["MouseLeave"]="e:RBXScriptSignal",["SizeRelativeOffset"]="p:Vector3",["ZIndex"]="p:number"}}
C.types["Handles"]={parent="HandlesBase",members={["Faces"]="p:Faces",["MouseButton1Down"]="e:RBXScriptSignal",["MouseButton1Up"]="e:RBXScriptSignal",["MouseDrag"]="e:RBXScriptSignal",["MouseEnter"]="e:RBXScriptSignal",["MouseLeave"]="e:RBXScriptSignal",["Style"]="p:EnumHandlesStyle"}}
C.types["HandlesBase"]={parent="PartAdornment",members={}}
C.types["HapticEffect"]={parent="Instance",members={["Ended"]="e:RBXScriptSignal",["GetWaveformKeys"]="m:?",["Looped"]="p:boolean",["Play"]="m:nil",["Position"]="p:Vector3",["Radius"]="p:number",["SetWaveformKeys"]="m:nil",["Stop"]="m:nil",["Type"]="p:EnumHapticEffectType"}}
C.types["HapticService"]={parent="Instance",members={["GetMotor"]="m:?",["IsMotorSupported"]="m:boolean",["IsVibrationSupported"]="m:boolean",["SetMotor"]="m:nil"}}
C.types["HarmonyService"]={parent="Instance",members={}}
C.types["Hat"]={parent="Accoutrement",members={}}
C.types["HeapProfilerService"]={parent="Instance",members={}}
C.types["HeatmapQueryService"]={parent="Instance",members={}}
C.types["HeatmapService"]={parent="Instance",members={}}
C.types["HeightmapImporterService"]={parent="Instance",members={}}
C.types["HiddenPlayerService"]={parent="Instance",members={}}
C.types["HiddenSurfaceRemovalAsset"]={parent="Instance",members={}}
C.types["Highlight"]={parent="Instance",members={["Adornee"]="p:Instance",["DepthMode"]="p:EnumHighlightDepthMode",["Enabled"]="p:boolean",["FillColor"]="p:Color3",["FillTransparency"]="p:number",["OutlineColor"]="p:Color3",["OutlineTransparency"]="p:number"}}
C.types["HingeConstraint"]={parent="Constraint",members={["ActuatorType"]="p:EnumActuatorType",["AngularResponsiveness"]="p:number",["AngularSpeed"]="p:number",["AngularVelocity"]="p:number",["CurrentAngle"]="p:number",["LimitsEnabled"]="p:boolean",["LowerAngle"]="p:number",["MotorMaxAcceleration"]="p:number",["MotorMaxTorque"]="p:number",["Radius"]="p:number",["Restitution"]="p:number",["ServoMaxTorque"]="p:number",["TargetAngle"]="p:number",["UpperAngle"]="p:number"}}
C.types["Hint"]={parent="Message",members={}}
C.types["Hole"]={parent="Feature",members={}}
C.types["Hopper"]={parent="Instance",members={}}
C.types["HopperBin"]={parent="BackpackItem",members={["Active"]="p:boolean",["BinType"]="p:EnumBinType",["Deselected"]="e:RBXScriptSignal",["ReplicatedSelected"]="e:RBXScriptSignal",["Selected"]="e:RBXScriptSignal"}}
C.types["HttpRbxApiService"]={parent="Instance",members={["RequestLimitedAsync"]="m:string"}}
C.types["HttpRequest"]={parent="Instance",members={}}
C.types["HttpService"]={parent="Instance",members={["CreateWebStreamClient"]="m:WebStreamClient",["GenerateGUID"]="m:string",["GetAsync"]="m:string",["GetSecret"]="m:Secret",["HttpEnabled"]="p:boolean",["JSONDecode"]="m:any",["JSONEncode"]="m:string",["PostAsync"]="m:string",["RequestAccessTokenScopesAsync"]="m:Secret",["RequestAsync"]="m:HttpResponseData",["UrlEncode"]="m:string"}}
C.types["Humanoid"]={parent="Instance",members={["AddAccessory"]="m:nil",["AddCustomStatus"]="m:boolean",["AddStatus"]="m:boolean",["ApplyAvatarRulesAsync"]="m:nil",["ApplyDescription"]="m:nil",["ApplyDescriptionAsync"]="m:nil",["ApplyDescriptionFinished"]="e:RBXScriptSignal",["ApplyDescriptionReset"]="m:nil",["ApplyDescriptionResetAsync"]="m:nil",["AutoJumpEnabled"]="p:boolean",["AutoRotate"]="p:boolean",["AutomaticScalingEnabled"]="p:boolean",["BreakJointsOnDeath"]="p:boolean",["BuildRigFromAttachments"]="m:nil",["CameraOffset"]="p:Vector3",["ChangeState"]="m:nil",["Climbing"]="e:RBXScriptSignal",["Died"]="e:RBXScriptSignal",["DisplayDistanceType"]="p:EnumHumanoidDisplayDistanceType",["DisplayName"]="p:string",["EquipTool"]="m:nil",["EvaluateStateMachine"]="p:boolean",["FallingDown"]="e:RBXScriptSignal",["FloorMaterial"]="p:EnumMaterial",["FreeFalling"]="e:RBXScriptSignal",["GetAccessories"]="m:?",["GetAppliedDescription"]="m:HumanoidDescription",["GetBodyPartR15"]="m:EnumBodyPartR15",["GetCanCollideOnDeath"]="m:boolean",["GetLimb"]="m:EnumLimb",["GetMoveVelocity"]="m:Vector3",["GetPlayingAnimationTracks"]="m:?",["GetRelativeVelocityAtFloor"]="m:Vector3",["GetState"]="m:EnumHumanoidStateType",["GetStateEnabled"]="m:boolean",["GetStatuses"]="m:?",["GettingUp"]="e:RBXScriptSignal",["HasCustomStatus"]="m:boolean",["HasStatus"]="m:boolean",["Health"]="p:number",["HealthChanged"]="e:RBXScriptSignal",["HealthDisplayDistance"]="p:number",["HealthDisplayType"]="p:EnumHumanoidHealthDisplayType",["HipHeight"]="p:number",["Jump"]="p:boolean",["JumpHeight"]="p:number",["JumpPower"]="p:number",["Jumping"]="e:RBXScriptSignal",["LoadAnimation"]="m:AnimationTrack",["MaxHealth"]="p:number",["MaxSlopeAngle"]="p:number",["Move"]="m:nil",["MoveDirection"]="p:Vector3",["MoveTo"]="m:nil",["MoveToFinished"]="e:RBXScriptSignal",["NameDisplayDistance"]="p:number",["NameOcclusion"]="p:EnumNameOcclusion",["PlatformStand"]="p:boolean",["PlatformStanding"]="e:RBXScriptSignal",["PlayEmote"]="m:boolean",["PlayEmoteAsync"]="m:boolean",["Ragdoll"]="e:RBXScriptSignal",["RemoveAccessories"]="m:nil",["RemoveCustomStatus"]="m:boolean",["RemoveStatus"]="m:boolean",["ReplaceBodyPartR15"]="m:boolean",["RequiresNeck"]="p:boolean",["RigType"]="p:EnumHumanoidRigType",["RootPart"]="p:BasePart",["Running"]="e:RBXScriptSignal",["SeatPart"]="p:?",["Seated"]="e:RBXScriptSignal",["SetStateEnabled"]="m:nil",["Sit"]="p:boolean",["StateChanged"]="e:RBXScriptSignal",["StateEnabledChanged"]="e:RBXScriptSignal",["Strafing"]="e:RBXScriptSignal",["Swimming"]="e:RBXScriptSignal",["TakeDamage"]="m:nil",["TargetPoint"]="p:Vector3",["Touched"]="e:RBXScriptSignal",["UnequipTools"]="m:nil",["UseJumpPower"]="p:boolean",["UsesAvatarCollider"]="p:boolean",["WalkSpeed"]="p:number",["WalkToPart"]="p:BasePart",["WalkToPoint"]="p:Vector3",["loadAnimation"]="m:AnimationTrack",["takeDamage"]="m:nil"}}
C.types["HumanoidController"]={parent="Controller",members={}}
C.types["HumanoidDescription"]={parent="Instance",members={["AddEmote"]="m:nil",["BackAccessory"]="p:string",["BodyTypeScale"]="p:number",["ClimbAnimation"]="p:number",["DepthScale"]="p:number",["EmotesChanged"]="e:RBXScriptSignal",["EquippedEmotesChanged"]="e:RBXScriptSignal",["Face"]="p:number",["FaceAccessory"]="p:string",["FallAnimation"]="p:number",["FrontAccessory"]="p:string",["GetAccessories"]="m:?",["GetEmotes"]="m:?",["GetEquippedEmotes"]="m:?",["GraphicTShirt"]="p:number",["HairAccessory"]="p:string",["HatAccessory"]="p:string",["Head"]="p:number",["HeadColor"]="p:Color3",["HeadScale"]="p:number",["HeightScale"]="p:number",["IdleAnimation"]="p:number",["JumpAnimation"]="p:number",["LeftArm"]="p:number",["LeftArmColor"]="p:Color3",["LeftLeg"]="p:number",["LeftLegColor"]="p:Color3",["MoodAnimation"]="p:number",["NeckAccessory"]="p:string",["Pants"]="p:number",["ProportionScale"]="p:number",["RemoveEmote"]="m:nil",["RightArm"]="p:number",["RightArmColor"]="p:Color3",["RightLeg"]="p:number",["RightLegColor"]="p:Color3",["RunAnimation"]="p:number",["SetAccessories"]="m:?",["SetEmotes"]="m:?",["SetEquippedEmotes"]="m:?",["Shirt"]="p:number",["ShouldersAccessory"]="p:string",["StaticFacialAnimation"]="p:boolean",["SwimAnimation"]="p:number",["Torso"]="p:number",["TorsoColor"]="p:Color3",["UseAvatarSettings"]="p:boolean",["WaistAccessory"]="p:string",["WalkAnimation"]="p:number",["WidthScale"]="p:number"}}
C.types["HumanoidRigDescription"]={parent="Instance",members={["Chest"]="p:Instance",["ChestRangeMax"]="p:Vector3",["ChestRangeMin"]="p:Vector3",["ChestSize"]="p:number",["ChestTposeAdjustment"]="p:CFrame",["GetJoint"]="m:Instance",["GetJointFromName"]="m:Instance",["GetJointNames"]="m:?",["GetR15JointLabels"]="m:?",["GetR15JointNames"]="m:?",["GetR6JointNames"]="m:?",["HeadBase"]="p:Instance",["HeadBaseRangeMax"]="p:Vector3",["HeadBaseRangeMin"]="p:Vector3",["HeadBaseSize"]="p:number",["HeadBaseTposeAdjustment"]="p:CFrame",["LeftAnkle"]="p:Instance",["LeftAnkleRangeMax"]="p:Vector3",["LeftAnkleRangeMin"]="p:Vector3",["LeftAnkleSize"]="p:number",["LeftAnkleTposeAdjustment"]="p:CFrame",["LeftClavicle"]="p:Instance",["LeftClavicleRangeMax"]="p:Vector3",["LeftClavicleRangeMin"]="p:Vector3",["LeftClavicleSize"]="p:number",["LeftClavicleTposeAdjustment"]="p:CFrame",["LeftElbow"]="p:Instance",["LeftElbowRangeMax"]="p:Vector3",["LeftElbowRangeMin"]="p:Vector3",["LeftElbowSize"]="p:number",["LeftElbowTposeAdjustment"]="p:CFrame",["LeftHip"]="p:Instance",["LeftHipRangeMax"]="p:Vector3",["LeftHipRangeMin"]="p:Vector3",["LeftHipSize"]="p:number",["LeftHipTposeAdjustment"]="p:CFrame",["LeftKnee"]="p:Instance",["LeftKneeRangeMax"]="p:Vector3",["LeftKneeRangeMin"]="p:Vector3",["LeftKneeSize"]="p:number",["LeftKneeTposeAdjustment"]="p:CFrame",["LeftShoulder"]="p:Instance",["LeftShoulderRangeMax"]="p:Vector3",["LeftShoulderRangeMin"]="p:Vector3",["LeftShoulderSize"]="p:number",["LeftShoulderTposeAdjustment"]="p:CFrame",["LeftToeBase"]="p:Instance",["LeftToeBaseRangeMax"]="p:Vector3",["LeftToeBaseRangeMin"]="p:Vector3",["LeftToeBaseSize"]="p:number",["LeftToeBaseTposeAdjustment"]="p:CFrame",["LeftWrist"]="p:Instance",["LeftWristRangeMax"]="p:Vector3",["LeftWristRangeMin"]="p:Vector3",["LeftWristSize"]="p:number",["LeftWristTposeAdjustment"]="p:CFrame",["Neck"]="p:Instance",["NeckRangeMax"]="p:Vector3",["NeckRangeMin"]="p:Vector3",["NeckSize"]="p:number",["NeckTposeAdjustment"]="p:CFrame",["OriginOffset"]="p:CFrame",["RightAnkle"]="p:Instance",["RightAnkleRangeMax"]="p:Vector3",["RightAnkleRangeMin"]="p:Vector3",["RightAnkleSize"]="p:number",["RightAnkleTposeAdjustment"]="p:CFrame",["RightClavicle"]="p:Instance",["RightClavicleRangeMax"]="p:Vector3",["RightClavicleRangeMin"]="p:Vector3",["RightClavicleSize"]="p:number",["RightClavicleTposeAdjustment"]="p:CFrame",["RightElbow"]="p:Instance",["RightElbowRangeMax"]="p:Vector3",["RightElbowRangeMin"]="p:Vector3",["RightElbowSize"]="p:number",["RightElbowTposeAdjustment"]="p:CFrame",["RightHip"]="p:Instance",["RightHipRangeMax"]="p:Vector3",["RightHipRangeMin"]="p:Vector3",["RightHipSize"]="p:number",["RightHipTposeAdjustment"]="p:CFrame",["RightKnee"]="p:Instance",["RightKneeRangeMax"]="p:Vector3",["RightKneeRangeMin"]="p:Vector3",["RightKneeSize"]="p:number",["RightKneeTposeAdjustment"]="p:CFrame",["RightShoulder"]="p:Instance",["RightShoulderRangeMax"]="p:Vector3",["RightShoulderRangeMin"]="p:Vector3",["RightShoulderSize"]="p:number",["RightShoulderTposeAdjustment"]="p:CFrame",["RightToeBase"]="p:Instance",["RightToeBaseRangeMax"]="p:Vector3",["RightToeBaseRangeMin"]="p:Vector3",["RightToeBaseSize"]="p:number",["RightToeBaseTposeAdjustment"]="p:CFrame",["RightWrist"]="p:Instance",["RightWristRangeMax"]="p:Vector3",["RightWristRangeMin"]="p:Vector3",["RightWristSize"]="p:number",["RightWristTposeAdjustment"]="p:CFrame",["Root"]="p:Instance",["RootRangeMax"]="p:Vector3",["RootRangeMin"]="p:Vector3",["RootSize"]="p:number",["RootTposeAdjustment"]="p:CFrame",["SetJoint"]="m:nil",["SetTposeAdjustment"]="m:nil",["Spine"]="p:Instance",["SpineRangeMax"]="p:Vector3",["SpineRangeMin"]="p:Vector3",["SpineSize"]="p:number",["SpineTposeAdjustment"]="p:CFrame",["Waist"]="p:Instance",["WaistRangeMax"]="p:Vector3",["WaistRangeMin"]="p:Vector3",["WaistSize"]="p:number",["WaistTposeAdjustment"]="p:CFrame"}}
C.types["IKControl"]={parent="Instance",members={["ChainRoot"]="p:Instance",["Enabled"]="p:boolean",["EndEffector"]="p:Instance",["EndEffectorOffset"]="p:CFrame",["GetChainCount"]="m:number",["GetChainLength"]="m:number",["GetNodeLocalCFrame"]="m:CFrame",["GetNodeWorldCFrame"]="m:CFrame",["GetRawFinalTarget"]="m:CFrame",["GetSmoothedFinalTarget"]="m:CFrame",["Offset"]="p:CFrame",["Pole"]="p:Instance",["Priority"]="p:number",["SmoothTime"]="p:number",["Target"]="p:Instance",["Type"]="p:EnumIKControlType",["Weight"]="p:number"}}
C.types["ILegacyStudioBridge"]={parent="Instance",members={}}
C.types["IXPService"]={parent="Instance",members={}}
C.types["ImageButton"]={parent="GuiButton",members={["HoverImage"]="p:ContentId",["HoverImageContent"]="p:Content",["Image"]="p:ContentId",["ImageColor3"]="p:Color3",["ImageContent"]="p:Content",["ImageRectOffset"]="p:Vector2",["ImageRectSize"]="p:Vector2",["ImageTransparency"]="p:number",["IsLoaded"]="p:boolean",["PressedImage"]="p:ContentId",["PressedImageContent"]="p:Content",["ResampleMode"]="p:EnumResamplerMode",["ScaleType"]="p:EnumScaleType",["SliceCenter"]="p:Rect",["SliceScale"]="p:number",["TileSize"]="p:UDim2"}}
C.types["ImageHandleAdornment"]={parent="HandleAdornment",members={["DoubleSided"]="p:boolean",["Image"]="p:ContentId",["ImageContent"]="p:Content",["Size"]="p:Vector2"}}
C.types["ImageLabel"]={parent="GuiLabel",members={["Image"]="p:ContentId",["ImageColor3"]="p:Color3",["ImageContent"]="p:Content",["ImageRectOffset"]="p:Vector2",["ImageRectSize"]="p:Vector2",["ImageTransparency"]="p:number",["IsLoaded"]="p:boolean",["ResampleMode"]="p:EnumResamplerMode",["ScaleType"]="p:EnumScaleType",["SliceCenter"]="p:Rect",["SliceScale"]="p:number",["TileSize"]="p:UDim2"}}
C.types["ImageScreenCaptureService"]={parent="Instance",members={}}
C.types["ImportSession"]={parent="Instance",members={["UploadComplete"]="e:RBXScriptSignal",["UploadProgress"]="e:RBXScriptSignal"}}
C.types["IncrementalPatchBuilder"]={parent="Instance",members={["AddPathsToBundle"]="p:boolean",["BuildDebouncePeriod"]="p:number",["HighCompression"]="p:boolean",["SerializePatch"]="p:boolean",["UseFileLevelCompressionInsteadOfChunk"]="p:boolean",["ZstdCompression"]="p:boolean"}}
C.types["InputAction"]={parent="Instance",members={["DisplayName"]="p:string",["Enabled"]="p:boolean",["Fire"]="m:nil",["GetState"]="m:any",["PreferredBinding"]="p:InputBinding",["Pressed"]="e:RBXScriptSignal",["Released"]="e:RBXScriptSignal",["StateChanged"]="e:RBXScriptSignal",["Type"]="p:EnumInputActionType"}}
C.types["InputActionLabel"]={parent="GuiObject",members={["FontFace"]="p:Font",["ImageColor3"]="p:Color3",["ImageTransparency"]="p:number",["InputAction"]="p:InputAction",["ResolvedImageContent"]="p:Content",["ResolvedText"]="p:string",["TextColor3"]="p:Color3",["TextSize"]="p:number",["TextTransparency"]="p:number",["TextWrapped"]="p:boolean",["TextXAlignment"]="p:EnumTextXAlignment",["TextYAlignment"]="p:EnumTextYAlignment"}}
C.types["InputBinding"]={parent="Instance",members={["Backward"]="p:EnumKeyCode",["ClampMagnitudeToOne"]="p:boolean",["Deadzone"]="p:NumberRange",["DisplayImage"]="p:Content",["DisplayName"]="p:string",["Down"]="p:EnumKeyCode",["Fire"]="m:nil",["Forward"]="p:EnumKeyCode",["KeyCode"]="p:EnumKeyCode",["Left"]="p:EnumKeyCode",["PointerIndex"]="p:number",["PressedThreshold"]="p:number",["PrimaryModifier"]="p:EnumKeyCode",["Recalibrate"]="m:nil",["ReleasedThreshold"]="p:number",["ResponseCurve"]="p:number",["Right"]="p:EnumKeyCode",["Scale"]="p:number",["SecondaryModifier"]="p:EnumKeyCode",["Type"]="p:EnumInputBindingType",["UIButton"]="p:GuiButton",["UIModifier"]="p:GuiButton",["Up"]="p:EnumKeyCode",["Vector2Scale"]="p:Vector2",["Vector3Scale"]="p:Vector3"}}
C.types["InputContext"]={parent="Instance",members={["Enabled"]="p:boolean",["Priority"]="p:number",["Sink"]="p:boolean"}}
C.types["InputDebugService"]={parent="Instance",members={}}
C.types["InputObject"]={parent="Instance",members={["Delta"]="p:Vector3",["IsModifierKeyDown"]="m:boolean",["KeyCode"]="p:EnumKeyCode",["Position"]="p:Vector3",["UserInputState"]="p:EnumUserInputState",["UserInputType"]="p:EnumUserInputType"}}
C.types["InputReplayService"]={parent="Instance",members={}}
C.types["InsertService"]={parent="Instance",members={["ApproveAssetId"]="m:nil",["ApproveAssetVersionId"]="m:nil",["CreateMeshPartAsync"]="m:MeshPart",["GetBaseCategories"]="m:?",["GetBaseSets"]="m:?",["GetCollection"]="m:?",["GetFreeDecals"]="m:?",["GetFreeDecalsAsync"]="m:?",["GetFreeModels"]="m:?",["GetFreeModelsAsync"]="m:?",["GetLatestAssetVersionAsync"]="m:number",["GetUserCategories"]="m:?",["GetUserSets"]="m:?",["Insert"]="m:nil",["InternalDelete"]="e:RBXScriptSignal",["LoadAsset"]="m:Instance",["LoadAssetVersion"]="m:Instance",["loadAsset"]="m:Instance"}}
C.types["Instance"]={parent="Object",members={["AddTag"]="m:nil",["AncestryChanged"]="e:RBXScriptSignal",["Archivable"]="p:boolean",["AttributeChanged"]="e:RBXScriptSignal",["Capabilities"]="p:SecurityCapabilities",["ChildAdded"]="e:RBXScriptSignal",["ChildRemoved"]="e:RBXScriptSignal",["ClearAllChildren"]="m:nil",["Clone"]="m:Instance",["DescendantAdded"]="e:RBXScriptSignal",["DescendantRemoving"]="e:RBXScriptSignal",["Destroy"]="m:nil",["Destroying"]="e:RBXScriptSignal",["FindFirstAncestor"]="m:Instance",["FindFirstAncestorOfClass"]="m:Instance",["FindFirstAncestorWhichIsA"]="m:Instance",["FindFirstChild"]="m:Instance",["FindFirstChildOfClass"]="m:Instance",["FindFirstChildWhichIsA"]="m:Instance",["FindFirstDescendant"]="m:Instance",["GetActor"]="m:Actor",["GetAttribute"]="m:unknown",["GetAttributeChangedSignal"]="m:?",["GetAttributes"]="m:?",["GetChildren"]="m:?",["GetDescendants"]="m:?",["GetFullName"]="m:string",["GetStyled"]="m:any",["GetStyledPropertyChangedSignal"]="m:RBXScriptSignal",["GetTags"]="m:?",["HasTag"]="m:boolean",["IsAncestorOf"]="m:boolean",["IsDescendantOf"]="m:boolean",["IsPropertyModified"]="m:boolean",["Name"]="p:string",["Parent"]="p:Instance",["QueryDescendants"]="m:?",["Remove"]="m:nil",["RemoveTag"]="m:nil",["ResetPropertyToDefault"]="m:nil",["Sandboxed"]="p:boolean",["SetAttribute"]="m:nil",["StyledPropertiesChanged"]="e:RBXScriptSignal",["WaitForChild"]="m:Instance",["children"]="m:?",["clone"]="m:Instance",["destroy"]="m:nil",["findFirstChild"]="m:Instance",["getChildren"]="m:?",["isDescendantOf"]="m:boolean",["remove"]="m:nil"}}
C.types["InstanceAdornment"]={parent="GuiBase3d",members={["Adornee"]="p:Instance"}}
C.types["InstanceExtensionsService"]={parent="Instance",members={}}
C.types["InstanceFileSyncService"]={parent="Instance",members={}}
C.types["InstanceHandle"]={parent=nil,members={["Get"]="m:Instance",["Wait"]="m:Instance"}}
C.types["InstanceRegistryService"]={parent="Instance",members={["GetIdentity"]="m:ScopedInstanceIdentity"}}
C.types["IntConstrainedValue"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["ConstrainedValue"]="p:number",["MaxValue"]="p:number",["MinValue"]="p:number",["Value"]="p:number"}}
C.types["IntValue"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["Value"]="p:number"}}
C.types["IntegrityService"]={parent="Instance",members={["EvaluatePlayerDeviceTrust"]="p:?"}}
C.types["IntentService"]={parent="Instance",members={}}
C.types["InternalMessagingService"]={parent="Instance",members={}}
C.types["InternalMessagingServiceVerifier"]={parent="Instance",members={}}
C.types["InternalSyncItem"]={parent="Instance",members={}}
C.types["InternalSyncService"]={parent="Instance",members={}}
C.types["IntersectOperation"]={parent="PartOperation",members={}}
C.types["InventoryPages"]={parent="Pages",members={}}
C.types["JointImportData"]={parent="BaseImportData",members={}}
C.types["JointInstance"]={parent="Instance",members={["Active"]="p:boolean",["C0"]="p:CFrame",["C1"]="p:CFrame",["Enabled"]="p:boolean",["Part0"]="p:BasePart",["Part1"]="p:BasePart"}}
C.types["JointsService"]={parent="Instance",members={["ClearJoinAfterMoveJoints"]="m:nil",["CreateJoinAfterMoveJoints"]="m:nil",["SetJoinAfterMoveInstance"]="m:nil",["SetJoinAfterMoveTarget"]="m:nil",["ShowPermissibleJoints"]="m:nil"}}
C.types["KeyboardService"]={parent="Instance",members={}}
C.types["Keyframe"]={parent="Instance",members={["AddMarker"]="m:nil",["AddPose"]="m:nil",["GetMarkers"]="m:?",["GetPoses"]="m:?",["RemoveMarker"]="m:nil",["RemovePose"]="m:nil",["Time"]="p:number"}}
C.types["KeyframeMarker"]={parent="Instance",members={["Value"]="p:string"}}
C.types["KeyframeSequence"]={parent="AnimationClip",members={["AddKeyframe"]="m:nil",["GetKeyframes"]="m:?",["RemoveKeyframe"]="m:nil"}}
C.types["KeyframeSequenceProvider"]={parent="Instance",members={["GetAnimations"]="m:Instance",["GetAnimationsAsync"]="m:Instance",["GetKeyframeSequenceAsync"]="m:Instance",["RegisterActiveKeyframeSequence"]="m:ContentId",["RegisterKeyframeSequence"]="m:ContentId"}}
C.types["LanguageService"]={parent="Instance",members={["GetCapabilitiesUsedInPackageAsync"]="m:?"}}
C.types["LayerCollector"]={parent="GuiBase2d",members={["Enabled"]="p:boolean",["GetGuiObjectsAtPosition"]="m:?",["GetLayoutNodeTree"]="m:?",["InputSinkEnabled"]="p:EnumRolloutState",["ResetOnSpawn"]="p:boolean",["ZIndexBehavior"]="p:EnumZIndexBehavior"}}
C.types["LegacyStudioBridge"]={parent="ILegacyStudioBridge",members={}}
C.types["Light"]={parent="Instance",members={["Brightness"]="p:number",["Color"]="p:Color3",["Enabled"]="p:boolean",["Shadows"]="p:boolean"}}
C.types["Lighting"]={parent="Instance",members={["Ambient"]="p:Color3",["AmbientOcclusionIntensity"]="p:number",["Brightness"]="p:number",["ClockTime"]="p:number",["ColorShift_Bottom"]="p:Color3",["ColorShift_Top"]="p:Color3",["EnvironmentDiffuseScale"]="p:number",["EnvironmentSpecularScale"]="p:number",["ExposureCompensation"]="p:number",["FogColor"]="p:Color3",["FogEnd"]="p:number",["FogStart"]="p:number",["GeographicLatitude"]="p:number",["GetMinutesAfterMidnight"]="m:number",["GetMoonDirection"]="m:Vector3",["GetMoonPhase"]="m:number",["GetSunDirection"]="m:Vector3",["GlobalShadows"]="p:boolean",["LightAttenuationMode"]="p:EnumLightAttenuationMode",["LightingChanged"]="e:RBXScriptSignal",["LightingStyle"]="p:EnumLightingStyle",["OutdoorAmbient"]="p:Color3",["PrioritizeLightingQuality"]="p:boolean",["SetMinutesAfterMidnight"]="m:nil",["ShadowSoftness"]="p:number",["TimeOfDay"]="p:string",["getMinutesAfterMidnight"]="m:number",["setMinutesAfterMidnight"]="m:nil"}}
C.types["LineForce"]={parent="Constraint",members={["ApplyAtCenterOfMass"]="p:boolean",["InverseSquareLaw"]="p:boolean",["Magnitude"]="p:number",["MaxForce"]="p:number",["ReactionForceEnabled"]="p:boolean"}}
C.types["LineHandleAdornment"]={parent="HandleAdornment",members={["Length"]="p:number",["Thickness"]="p:number"}}
C.types["LinearVelocity"]={parent="Constraint",members={["ForceLimitMode"]="p:EnumForceLimitMode",["ForceLimitsEnabled"]="p:boolean",["LineDirection"]="p:Vector3",["LineVelocity"]="p:number",["MaxAxesForce"]="p:Vector3",["MaxForce"]="p:number",["MaxPlanarAxesForce"]="p:Vector2",["PlaneVelocity"]="p:Vector2",["PrimaryTangentAxis"]="p:Vector3",["ReactionForceEnabled"]="p:boolean",["RelativeTo"]="p:EnumActuatorRelativeTo",["SecondaryTangentAxis"]="p:Vector3",["VectorVelocity"]="p:Vector3",["VelocityConstraintMode"]="p:EnumVelocityConstraintMode"}}
C.types["LinkedInstanceService"]={parent="Instance",members={["GetLinkedInstances"]="m:?",["GetOverrides"]="m:DataModelDiff",["IsLinked"]="m:boolean",["OverrideStateChanged"]="e:RBXScriptSignal",["OverridesCleared"]="e:RBXScriptSignal",["RevertAttributeOverridesAsync"]="m:nil",["RevertInstanceOverridesAsync"]="m:nil",["RevertPackageOverridesAsync"]="m:nil",["RevertPropertyOverridesAsync"]="m:nil",["Unlink"]="m:nil"}}
C.types["LinkingService"]={parent="Instance",members={}}
C.types["LiveScriptingService"]={parent="Instance",members={}}
C.types["LiveSyncService"]={parent="Instance",members={["GetSyncState"]="m:?",["HasSyncedInstances"]="p:boolean",["SyncStatusChanged"]="e:RBXScriptSignal"}}
C.types["LoadedFile"]={parent="Object",members={}}
C.types["LoadedFileService"]={parent="Instance",members={}}
C.types["LocalDebuggerConnection"]={parent="DebuggerConnection",members={}}
C.types["LocalScript"]={parent="Script",members={}}
C.types["LocalStorageService"]={parent="Instance",members={}}
C.types["LocalizationService"]={parent="Instance",members={["GetCorescriptLocalizations"]="m:?",["GetCountryRegionForPlayerAsync"]="m:string",["GetTableEntries"]="m:?",["GetTranslatorForLocaleAsync"]="m:Translator",["GetTranslatorForPlayer"]="m:Translator",["GetTranslatorForPlayerAsync"]="m:Translator",["RobloxLocaleId"]="p:string",["SystemLocaleId"]="p:string"}}
C.types["LocalizationTable"]={parent="Instance",members={["GetContents"]="m:string",["GetEntries"]="m:?",["GetString"]="m:string",["GetTranslator"]="m:Translator",["RemoveEntry"]="m:nil",["RemoveEntryValue"]="m:nil",["RemoveKey"]="m:nil",["RemoveTargetLocale"]="m:nil",["SetContents"]="m:nil",["SetEntries"]="m:nil",["SetEntry"]="m:nil",["SetEntryContext"]="m:nil",["SetEntryExample"]="m:nil",["SetEntryKey"]="m:nil",["SetEntrySource"]="m:nil",["SetEntryValue"]="m:nil",["SourceLocaleId"]="p:string"}}
C.types["LodDataEntity"]={parent="Instance",members={["EntityLodEnabled"]="p:boolean"}}
C.types["LodDataService"]={parent="Instance",members={}}
C.types["LogReporterService"]={parent="Instance",members={}}
C.types["LogService"]={parent="Instance",members={["ClearOutput"]="m:nil",["Error"]="m:nil",["GetLogHistory"]="m:?",["GetLogHistoryAsync"]="m:?",["GetLogger"]="m:Logger",["Info"]="m:nil",["Log"]="m:nil",["MessageOut"]="e:RBXScriptSignal",["Output"]="m:nil",["Warn"]="m:nil"}}
C.types["Logger"]={parent="Object",members={["Error"]="m:nil",["FullPath"]="p:string",["GetLogger"]="m:Logger",["Info"]="m:nil",["Log"]="m:nil",["MessageOut"]="e:RBXScriptSignal",["Name"]="p:string",["Output"]="m:nil",["Warn"]="m:nil"}}
C.types["LoginService"]={parent="Instance",members={}}
C.types["LuaSettings"]={parent="Instance",members={}}
C.types["LuaSourceContainer"]={parent="Instance",members={}}
C.types["LuaWebService"]={parent="Instance",members={}}
C.types["LuauExpression"]={parent="Object",members={}}
C.types["LuauExpressionService"]={parent="Instance",members={}}
C.types["LuauScriptAnalyzerService"]={parent="Instance",members={}}
C.types["MLModelDeliveryService"]={parent="Instance",members={}}
C.types["MLService"]={parent="Instance",members={["CreateSessionAsync"]="m:MLSession",["IsPostProcessReady"]="m:boolean",["LoadPostProcessModelAsync"]="m:nil",["SetPostProcessEnabled"]="m:nil"}}
C.types["MLSession"]={parent="Object",members={["ForwardAsync"]="m:?"}}
C.types["MakeupDescription"]={parent="Instance",members={["AssetId"]="p:number",["GetAppliedInstance"]="m:Instance",["Instance"]="p:Instance",["MakeupType"]="p:EnumMakeupType",["Order"]="p:number"}}
C.types["ManualGlue"]={parent="ManualSurfaceJointInstance",members={}}
C.types["ManualSurfaceJointInstance"]={parent="JointInstance",members={}}
C.types["ManualWeld"]={parent="ManualSurfaceJointInstance",members={}}
C.types["MarkerCurve"]={parent="Instance",members={["GetMarkerAtIndex"]="m:?",["GetMarkers"]="m:?",["InsertMarkerAtTime"]="m:?",["Length"]="p:number",["RemoveMarkerAtIndex"]="m:number"}}
C.types["MarketplaceService"]={parent="Instance",members={["BindReceiptHandler"]="m:RBXScriptConnection",["CanUsersTransferRobuxAsync"]="m:EnumRobuxTransferEligibility",["GetDeveloperProductsAsync"]="m:Pages",["GetPassOwnershipAsync"]="m:?",["GetProductInfo"]="m:?",["GetProductInfoAsync"]="m:?",["GetRobloxSubscriptionDetailsAsync"]="m:?",["GetSubscriptionProductInfoAsync"]="m:?",["GetUserSubscriptionDetailsAsync"]="m:?",["GetUserSubscriptionPaymentHistoryAsync"]="m:?",["GetUserSubscriptionStatusAsync"]="m:?",["GetUsersPriceLevelsAsync"]="m:?",["OpenShop"]="m:nil",["PlayerOwnsAsset"]="m:boolean",["PlayerOwnsAssetAsync"]="m:boolean",["PlayerOwnsBundle"]="m:boolean",["PlayerOwnsBundleAsync"]="m:boolean",["ProcessReceipt"]="p:?",["PromptBulkPurchase"]="m:nil",["PromptBulkPurchaseFinished"]="e:RBXScriptSignal",["PromptBundlePurchase"]="m:nil",["PromptBundlePurchaseFinished"]="e:RBXScriptSignal",["PromptCancelSubscription"]="m:nil",["PromptGamePassPurchase"]="m:nil",["PromptGamePassPurchaseFinished"]="e:RBXScriptSignal",["PromptPremiumPurchase"]="m:nil",["PromptPremiumPurchaseFinished"]="e:RBXScriptSignal",["PromptProductPurchase"]="m:nil",["PromptProductPurchaseFinished"]="e:RBXScriptSignal",["PromptPurchase"]="m:nil",["PromptPurchaseFinished"]="e:RBXScriptSignal",["PromptRobloxSubscriptionPurchase"]="m:nil",["PromptRobloxSubscriptionPurchaseFinished"]="e:RBXScriptSignal",["PromptRobuxTransferAsync"]="m:string",["PromptSubscriptionPurchase"]="m:nil",["PromptSubscriptionPurchaseFinished"]="e:RBXScriptSignal",["PromptVIPServerPurchase"]="m:nil",["RankProductsAsync"]="m:RankedItemArray",["RecommendTopProductsAsync"]="m:RankedItemArray",["UserOwnsGamePassAsync"]="m:boolean"}}
C.types["MatchmakingService"]={parent="Instance",members={["GetServerAttribute"]="m:?",["InitializeServerAttributesForStudio"]="m:?",["SetServerAttribute"]="m:?"}}
C.types["MaterialGenerationService"]={parent="Instance",members={}}
C.types["MaterialImportData"]={parent="BaseImportData",members={["DiffuseFilePath"]="p:string",["DiffuseVersionedAssetId"]="p:number",["EmissiveFilePath"]="p:string",["EmissiveVersionedAssetId"]="p:number",["IsPbr"]="p:boolean",["MetalnessFilePath"]="p:string",["MetalnessVersionedAssetId"]="p:number",["NormalFilePath"]="p:string",["NormalVersionedAssetId"]="p:number",["RoughnessFilePath"]="p:string",["RoughnessVersionedAssetId"]="p:number"}}
C.types["MaterialService"]={parent="Instance",members={["GetBaseMaterialOverride"]="m:string",["GetMaterialVariant"]="m:MaterialVariant",["SetBaseMaterialOverride"]="m:nil"}}
C.types["MaterialVariant"]={parent="Instance",members={["AlphaMode"]="p:EnumAlphaMode",["BaseMaterial"]="p:EnumMaterial",["CustomPhysicalProperties"]="p:PhysicalProperties",["EmissiveStrength"]="p:number",["EmissiveTint"]="p:Color3",["MaterialPattern"]="p:EnumMaterialPattern",["StudsPerTile"]="p:number"}}
C.types["MemStorageConnection"]={parent="Instance",members={}}
C.types["MemStorageService"]={parent="Instance",members={}}
C.types["MemoryStoreDistributedCounter"]={parent="Instance",members={["GetAsync"]="m:number",["IncrementAsync"]="m:number"}}
C.types["MemoryStoreHashMap"]={parent="Instance",members={["GetAsync"]="m:any",["ListItemsAsync"]="m:MemoryStoreHashMapPages",["RemoveAsync"]="m:nil",["SetAsync"]="m:boolean",["UpdateAsync"]="m:any"}}
C.types["MemoryStoreHashMapPages"]={parent="Pages",members={}}
C.types["MemoryStoreQueue"]={parent="Instance",members={["AddAsync"]="m:nil",["GetSizeAsync"]="m:number",["ReadAsync"]="m:?",["RemoveAsync"]="m:nil"}}
C.types["MemoryStoreService"]={parent="Instance",members={["GetDistributedCounter"]="m:MemoryStoreDistributedCounter",["GetHashMap"]="m:MemoryStoreHashMap",["GetQueue"]="m:MemoryStoreQueue",["GetSortedMap"]="m:MemoryStoreSortedMap"}}
C.types["MemoryStoreSortedMap"]={parent="Instance",members={["GetAsync"]="m:?",["GetRangeAsync"]="m:?",["GetSizeAsync"]="m:number",["RemoveAsync"]="m:nil",["SetAsync"]="m:boolean",["UpdateAsync"]="m:?"}}
C.types["MeshContentProvider"]={parent="CacheableContentProvider",members={}}
C.types["MeshImportData"]={parent="BaseImportData",members={["Anchored"]="p:boolean",["CageManifold"]="p:boolean",["CageMeshIntersectedPreview"]="p:boolean",["CageMeshNotIntersected"]="p:boolean",["CageNoOverlappingVertices"]="p:boolean",["CageNonManifoldPreview"]="p:boolean",["CageOverlappingVerticesPreview"]="p:boolean",["CageUVMatched"]="p:boolean",["CageUVMisMatchedPreview"]="p:boolean",["Dimensions"]="p:Vector3",["DoubleSided"]="p:boolean",["IgnoreVertexColors"]="p:boolean",["IrrelevantCageModifiedPreview"]="p:boolean",["MeshHoleDetectedPreview"]="p:boolean",["MeshNoHoleDetected"]="p:boolean",["NoIrrelevantCageModified"]="p:boolean",["NoOuterCageFarExtendedFromMesh"]="p:boolean",["OuterCageFarExtendedFromMeshPreview"]="p:boolean",["PolygonCount"]="p:number",["UseImportedPivot"]="p:boolean",["VersionedAssetId"]="p:number"}}
C.types["MeshPart"]={parent="TriangleMeshPart",members={["ApplyMesh"]="m:nil",["DoubleSided"]="p:boolean",["GetSurfaceSlotsAsync"]="m:?",["HasSkinnedMesh"]="p:boolean",["MeshContent"]="p:Content",["MeshId"]="p:ContentId",["RenderFidelity"]="p:EnumRenderFidelity",["TextureContent"]="p:Content",["TextureID"]="p:ContentId"}}
C.types["Message"]={parent="Instance",members={["Text"]="p:string"}}
C.types["MessageBusConnection"]={parent="Instance",members={}}
C.types["MessageBusService"]={parent="Instance",members={}}
C.types["MessagingService"]={parent="Instance",members={["PublishAsync"]="m:nil",["SubscribeAsync"]="m:RBXScriptConnection"}}
C.types["MetaBreakpoint"]={parent="Instance",members={}}
C.types["MetaBreakpointContext"]={parent="Instance",members={}}
C.types["MetaBreakpointManager"]={parent="Instance",members={}}
C.types["MicroProfilerService"]={parent="Instance",members={["DataChanged"]="e:RBXScriptSignal",["GetDataInRange"]="m:number",["GetDataSize"]="m:number",["ProcessCommand"]="m:number"}}
C.types["Model"]={parent="PVInstance",members={["AddPersistentPlayer"]="m:nil",["BreakJoints"]="m:nil",["ExplorerIconContent"]="p:Content",["GetBoundingBox"]="m:?",["GetExtentsSize"]="m:Vector3",["GetModelCFrame"]="m:CFrame",["GetModelSize"]="m:Vector3",["GetPersistentPlayers"]="m:?",["GetPrimaryPartCFrame"]="m:CFrame",["GetScale"]="m:number",["LevelOfDetail"]="p:EnumModelLevelOfDetail",["MakeJoints"]="m:nil",["ModelStreamingMode"]="p:EnumModelStreamingMode",["MoveTo"]="m:nil",["PrimaryPart"]="p:BasePart",["RemovePersistentPlayer"]="m:nil",["ResetOrientationToIdentity"]="m:nil",["ScaleTo"]="m:nil",["SetIdentityOrientation"]="m:nil",["SetPrimaryPartCFrame"]="m:nil",["TranslateBy"]="m:nil",["WorldPivot"]="p:CFrame",["breakJoints"]="m:nil",["makeJoints"]="m:nil",["move"]="m:nil",["moveTo"]="m:nil"}}
C.types["ModelInfoService"]={parent="Instance",members={}}
C.types["ModerationService"]={parent="Instance",members={["BindReviewableContentEventProcessor"]="m:RBXScriptConnection",["BindViolationProcessor"]="m:RBXScriptConnection",["CreateReviewableContentAsync"]="m:string",["CreateReviewableContentKey"]="m:string",["InternalRequestReviewableContentReviewAsync"]="m:nil",["MockViolationCallbackAsync"]="m:nil"}}
C.types["ModuleScript"]={parent="LuaSourceContainer",members={["Source"]="p:ProtectedString"}}
C.types["MomentsService"]={parent="Instance",members={}}
C.types["Motor"]={parent="JointInstance",members={["CurrentAngle"]="p:number",["DesiredAngle"]="p:number",["MaxVelocity"]="p:number",["SetDesiredAngle"]="m:nil"}}
C.types["Motor6D"]={parent="Motor",members={["Transform"]="p:CFrame"}}
C.types["MotorFeature"]={parent="Feature",members={}}
C.types["Mouse"]={parent="Instance",members={["Button1Down"]="e:RBXScriptSignal",["Button1Up"]="e:RBXScriptSignal",["Button2Down"]="e:RBXScriptSignal",["Button2Up"]="e:RBXScriptSignal",["Hit"]="p:CFrame",["Icon"]="p:ContentId",["IconContent"]="p:Content",["Idle"]="e:RBXScriptSignal",["Move"]="e:RBXScriptSignal",["Origin"]="p:CFrame",["Target"]="p:BasePart",["TargetFilter"]="p:Instance",["TargetSurface"]="p:EnumNormalId",["UnitRay"]="p:Ray",["ViewSizeX"]="p:number",["ViewSizeY"]="p:number",["WheelBackward"]="e:RBXScriptSignal",["WheelForward"]="e:RBXScriptSignal",["X"]="p:number",["Y"]="p:number"}}
C.types["MouseService"]={parent="Instance",members={}}
C.types["MultipleDocumentInterfaceInstance"]={parent="Instance",members={}}
C.types["NavigationGenerator"]={parent="Instance",members={}}
C.types["NavigationLink"]={parent="Instance",members={}}
C.types["NavigationModifier"]={parent="Instance",members={}}
C.types["NavigationService"]={parent="Instance",members={}}
C.types["NegateOperation"]={parent="PartOperation",members={}}
C.types["NetworkClient"]={parent="NetworkPeer",members={["ConnectionAccepted"]="e:RBXScriptSignal",["ConnectionFailed"]="e:RBXScriptSignal"}}
C.types["NetworkMarker"]={parent="Instance",members={["Received"]="e:RBXScriptSignal"}}
C.types["NetworkPeer"]={parent="Instance",members={}}
C.types["NetworkReplicator"]={parent="Instance",members={["GetPlayer"]="m:Instance"}}
C.types["NetworkServer"]={parent="NetworkPeer",members={["EncryptStringForPlayerId"]="m:string"}}
C.types["NetworkSettings"]={parent="Instance",members={["HttpProxyEnabled"]="p:boolean",["HttpProxyURL"]="p:string",["IncomingReplicationLag"]="p:number",["PrintJoinSizeBreakdown"]="p:boolean",["PrintPhysicsErrors"]="p:boolean",["PrintStreamInstanceQuota"]="p:boolean",["RandomizeJoinInstanceOrder"]="p:boolean",["RenderStreamedRegions"]="p:boolean",["ShowActiveAnimationAsset"]="p:boolean"}}
C.types["NoCollisionConstraint"]={parent="Instance",members={["Enabled"]="p:boolean",["Part0"]="p:BasePart",["Part1"]="p:BasePart"}}
C.types["Noise"]={parent="Instance",members={}}
C.types["NonReplicatedCSGDictionaryService"]={parent="FlyweightService",members={}}
C.types["NotificationService"]={parent="Instance",members={["Roblox17sConnectionChanged"]="e:RBXScriptSignal",["Roblox17sEventReceived"]="e:RBXScriptSignal"}}
C.types["NumberPose"]={parent="PoseBase",members={["Value"]="p:number"}}
C.types["NumberRange"]={parent=nil,members={["Max"]="p:number",["Min"]="p:number"}}
C.types["NumberSequence"]={parent=nil,members={["Keypoints"]="p:?"}}
C.types["NumberSequenceKeypoint"]={parent=nil,members={["Envelope"]="p:number",["Time"]="p:number",["Value"]="p:number"}}
C.types["NumberValue"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["Value"]="p:number"}}
C.types["Object"]={parent=nil,members={["Changed"]="e:RBXScriptSignal",["ClassName"]="p:string",["GetPropertyChangedSignal"]="m:?",["IsA"]="m:boolean",["isA"]="m:boolean"}}
C.types["ObjectValue"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["Value"]="p:Instance"}}
C.types["OmniRecommendationsService"]={parent="Instance",members={}}
C.types["OpenCloudApiV1"]={parent="Instance",members={["CreateModel"]="m:OpenCloudModel",["CreateUserNotificationAsync"]="m:OpenCloudModel"}}
C.types["OpenCloudService"]={parent="Instance",members={["GetApiV1"]="m:OpenCloudApiV1",["InvokeAsync"]="m:?"}}
C.types["OperationGraph"]={parent="Instance",members={}}
C.types["OrderedDataStore"]={parent="GlobalDataStore",members={["GetAsync"]="m:?",["GetSortedAsync"]="m:DataStorePages",["RemoveAsync"]="m:?",["SetAsync"]="m:string",["UpdateAsync"]="m:?"}}
C.types["OutfitPages"]={parent="Pages",members={}}
C.types["OutputLink"]={parent="Object",members={}}
C.types["OverlapParams"]={parent=nil,members={["AddToFilter"]="m:nil",["BruteForceAllSlow"]="p:boolean",["CollisionGroup"]="p:string",["ExcludeInstances"]="p:?",["FilterDescendantsInstances"]="p:?",["FilterType"]="p:EnumRaycastFilterType",["IncludeInstances"]="p:?",["MaxParts"]="p:number",["RespectCanCollide"]="p:boolean",["Tolerance"]="p:number"}}
C.types["PVAdornment"]={parent="GuiBase3d",members={["Adornee"]="p:PVInstance"}}
C.types["PVInstance"]={parent="Instance",members={["GetPivot"]="m:CFrame",["PivotTo"]="m:nil"}}
C.types["PackageLink"]={parent="Instance",members={["DefaultName"]="p:string",["PackageContent"]="p:Content",["PackageId"]="p:ContentId",["SerializedDefaultAttributes"]="p:BinaryString",["VersionNumber"]="p:number"}}
C.types["PackageService"]={parent="Instance",members={}}
C.types["PackageUIService"]={parent="Instance",members={}}
C.types["Packages"]={parent="Instance",members={}}
C.types["Pages"]={parent="Instance",members={["AdvanceToNextPageAsync"]="m:nil",["GetCurrentPage"]="m:?",["IsFinished"]="p:boolean"}}
C.types["Pants"]={parent="Clothing",members={["PantsTemplate"]="p:ContentId",["PantsTemplateContent"]="p:Content"}}
C.types["ParabolaAdornment"]={parent="PVAdornment",members={}}
C.types["Part"]={parent="FormFactorPart",members={["Shape"]="p:EnumPartType"}}
C.types["PartAdornment"]={parent="GuiBase3d",members={["Adornee"]="p:BasePart"}}
C.types["PartOperation"]={parent="TriangleMeshPart",members={["RenderFidelity"]="p:EnumRenderFidelity",["SmoothingAngle"]="p:number",["SubstituteGeometry"]="m:nil",["TriangleCount"]="p:number",["UsePartColor"]="p:boolean"}}
C.types["PartOperationAsset"]={parent="Instance",members={}}
C.types["ParticipantHandle"]={parent="Object",members={["Click"]="m:string",["InputText"]="m:string",["InvokePluginCommand"]="m:string",["Launch"]="m:string",["Screenshot"]="m:string",["Scroll"]="m:string",["Shutdown"]="m:string"}}
C.types["ParticleEmitter"]={parent="Instance",members={["Acceleration"]="p:Vector3",["AlphaErosion"]="p:NumberSequence",["BaseWarpStrength"]="p:NumberSequence",["Brightness"]="p:number",["Clear"]="m:nil",["Color"]="p:ColorSequence",["DetailContent"]="p:Content",["DetailEnabled"]="p:boolean",["DetailRotSpeed"]="p:NumberRange",["DetailRotation"]="p:NumberRange",["DetailScrollSpeedX"]="p:NumberSequence",["DetailScrollSpeedY"]="p:NumberSequence",["DetailSize"]="p:NumberSequence",["DetailSquash"]="p:NumberSequence",["DetailWarpStrength"]="p:NumberSequence",["Drag"]="p:number",["EmissionDirection"]="p:EnumNormalId",["Emit"]="m:nil",["Enabled"]="p:boolean",["FlipbookBlendFrames"]="p:boolean",["FlipbookFramerate"]="p:NumberRange",["FlipbookIncompatible"]="p:string",["FlipbookLayout"]="p:EnumParticleFlipbookLayout",["FlipbookMode"]="p:EnumParticleFlipbookMode",["FlipbookSizeX"]="p:number",["FlipbookSizeY"]="p:number",["FlipbookStartRandom"]="p:boolean",["Lifetime"]="p:NumberRange",["LightEmission"]="p:number",["LightInfluence"]="p:number",["LocalTransparencyModifier"]="p:number",["LockedToPart"]="p:boolean",["OnClearRequested"]="e:RBXScriptSignal",["OnEmitRequested"]="e:RBXScriptSignal",["Orientation"]="p:EnumParticleOrientation",["Rate"]="p:number",["RotSpeed"]="p:NumberRange",["Rotation"]="p:NumberRange",["Shape"]="p:EnumParticleEmitterShape",["ShapeInOut"]="p:EnumParticleEmitterShapeInOut",["ShapePartial"]="p:number",["ShapeStyle"]="p:EnumParticleEmitterShapeStyle",["Size"]="p:NumberSequence",["Speed"]="p:NumberRange",["SpreadAngle"]="p:Vector2",["Squash"]="p:NumberSequence",["Texture"]="p:ContentId",["TextureContent"]="p:Content",["TimeScale"]="p:number",["Transparency"]="p:NumberSequence",["VelocityInheritance"]="p:number",["WarpContent"]="p:Content",["WarpEnabled"]="p:boolean",["WarpRotSpeed"]="p:NumberRange",["WarpRotation"]="p:NumberRange",["WarpScrollSpeedX"]="p:NumberSequence",["WarpScrollSpeedY"]="p:NumberSequence",["WarpSize"]="p:NumberSequence",["WarpSquash"]="p:NumberSequence",["WindAffectsDrag"]="p:boolean",["ZOffset"]="p:number"}}
C.types["ParticleEmitter2D"]={parent="Instance",members={["Acceleration"]="p:Vector2",["AlphaErosion"]="p:NumberSequence",["BaseWarpStrength"]="p:NumberSequence",["Blend"]="p:number",["Brightness"]="p:number",["Clear"]="m:nil",["Color"]="p:ColorSequence",["DetailContent"]="p:Content",["DetailEnabled"]="p:boolean",["DetailRotSpeed"]="p:NumberRange",["DetailRotation"]="p:NumberRange",["DetailScrollSpeedX"]="p:NumberSequence",["DetailScrollSpeedY"]="p:NumberSequence",["DetailSize"]="p:NumberSequence",["DetailSquash"]="p:NumberSequence",["DetailWarpStrength"]="p:NumberSequence",["Drag"]="p:number",["EmissionAngle"]="p:number",["EmissionMode"]="p:EnumParticleEmitter2DEmissionMode",["EmissionOffset"]="p:Vector2",["EmissionSpread"]="p:Vector2",["Emit"]="m:nil",["Enabled"]="p:boolean",["FlipbookBlendFrames"]="p:boolean",["FlipbookFramerate"]="p:NumberRange",["FlipbookLayout"]="p:EnumParticleFlipbookLayout",["FlipbookMode"]="p:EnumParticleFlipbookMode",["FlipbookSizeX"]="p:number",["FlipbookSizeY"]="p:number",["FlipbookStartRandom"]="p:boolean",["Lifetime"]="p:NumberRange",["LightInfluence"]="p:number",["LockedToParent"]="p:boolean",["Rate"]="p:number",["RotSpeed"]="p:NumberRange",["Rotation"]="p:NumberRange",["Size"]="p:NumberSequence",["Speed"]="p:NumberRange",["SpreadAngle"]="p:number",["Squash"]="p:NumberSequence",["TextureContent"]="p:Content",["TimeScale"]="p:number",["Transparency"]="p:NumberSequence",["WarpContent"]="p:Content",["WarpEnabled"]="p:boolean",["WarpRotSpeed"]="p:NumberRange",["WarpRotation"]="p:NumberRange",["WarpScrollSpeedX"]="p:NumberSequence",["WarpScrollSpeedY"]="p:NumberSequence",["WarpSize"]="p:NumberSequence",["WarpSquash"]="p:NumberSequence",["ZIndex"]="p:number"}}
C.types["PartyEmulatorService"]={parent="Instance",members={}}
C.types["PatchBundlerFileWatch"]={parent="Instance",members={}}
C.types["PatchMapping"]={parent="Instance",members={["FlattenTree"]="p:boolean",["PatchId"]="p:string",["TargetPath"]="p:string"}}
C.types["Path"]={parent="Instance",members={["Blocked"]="e:RBXScriptSignal",["CheckOcclusionAsync"]="m:number",["ComputeAsync"]="m:nil",["GetPointCoordinates"]="m:?",["GetWaypoints"]="m:?",["Status"]="p:EnumPathStatus",["Unblocked"]="e:RBXScriptSignal"}}
C.types["Path2D"]={parent="GuiBase",members={["Closed"]="p:boolean",["Color3"]="p:Color3",["ControlPointChanged"]="e:RBXScriptSignal",["GetBoundingRect"]="m:Rect",["GetControlPoint"]="m:Path2DControlPoint",["GetControlPoints"]="m:?",["GetLength"]="m:number",["GetMaxControlPoints"]="m:number",["GetPositionOnCurve"]="m:UDim2",["GetPositionOnCurveArcLength"]="m:UDim2",["GetTangentOnCurve"]="m:Vector2",["GetTangentOnCurveArcLength"]="m:Vector2",["InsertControlPoint"]="m:nil",["RemoveControlPoint"]="m:nil",["SetControlPoints"]="m:nil",["Thickness"]="p:number",["UpdateControlPoint"]="m:nil",["Visible"]="p:boolean",["ZIndex"]="p:number"}}
C.types["Path2DControlPoint"]={parent=nil,members={["LeftTangent"]="p:UDim2",["Position"]="p:UDim2",["RightTangent"]="p:UDim2"}}
C.types["Path3D"]={parent="Instance",members={}}
C.types["PathWaypoint"]={parent=nil,members={["Action"]="p:EnumPathWaypointAction",["Label"]="p:string",["Position"]="p:Vector3"}}
C.types["PathfindingLink"]={parent="Instance",members={["Attachment0"]="p:Attachment",["Attachment1"]="p:Attachment",["IsBidirectional"]="p:boolean",["Label"]="p:string"}}
C.types["PathfindingModifier"]={parent="Instance",members={["Label"]="p:string",["PassThrough"]="p:boolean"}}
C.types["PathfindingService"]={parent="Instance",members={["ComputeRawPathAsync"]="m:Path",["ComputeSmoothPathAsync"]="m:Path",["CreatePath"]="m:Path",["FindPathAsync"]="m:Path"}}
C.types["PausedState"]={parent="Instance",members={}}
C.types["PausedStateBreakpoint"]={parent="PausedState",members={}}
C.types["PausedStateException"]={parent="PausedState",members={}}
C.types["PerformanceControlService"]={parent="Instance",members={}}
C.types["PermissionsService"]={parent="Instance",members={}}
C.types["PhysicalProperties"]={parent=nil,members={["AcousticAbsorption"]="p:number",["Density"]="p:number",["Elasticity"]="p:number",["ElasticityWeight"]="p:number",["Friction"]="p:number",["FrictionWeight"]="p:number"}}
C.types["PhysicsActivitySensor"]={parent="SensorBase",members={["Active"]="p:boolean",["Position"]="p:Vector3",["Size"]="p:Vector3"}}
C.types["PhysicsService"]={parent="Instance",members={["CollisionGroupContainsPart"]="m:boolean",["CollisionGroupSetCollidable"]="m:nil",["CollisionGroupsAreCollidable"]="m:boolean",["CreateCollisionGroup"]="m:number",["GetCollisionGroupId"]="m:number",["GetCollisionGroupName"]="m:string",["GetCollisionGroups"]="m:?",["GetMaxCollisionGroups"]="m:number",["GetRegisteredCollisionGroups"]="m:?",["IsCollisionGroupRegistered"]="m:boolean",["RegisterCollisionGroup"]="m:nil",["RemoveCollisionGroup"]="m:nil",["RenameCollisionGroup"]="m:nil",["SetPartCollisionGroup"]="m:nil",["UnregisterCollisionGroup"]="m:nil"}}
C.types["PhysicsSettings"]={parent="Instance",members={}}
C.types["PickedFile"]={parent="Object",members={}}
C.types["PinShortcutService"]={parent="Instance",members={}}
C.types["PitchShiftSoundEffect"]={parent="SoundEffect",members={["Octave"]="p:number"}}
C.types["PlaceAssetIdsService"]={parent="Instance",members={}}
C.types["PlaceSettings"]={parent="Instance",members={["GetActiveRollouts"]="m:?",["GetAnimationClipsMode"]="m:EnumAvatarSettingsAnimationClipsMode",["GetAppearanceMode"]="m:EnumAvatarSettingsAppearanceMode",["GetAvatarType"]="m:EnumGameAvatarType",["GetCustomAccessoryMode"]="m:EnumAvatarSettingsCustomAccessoryMode",["GetCustomBackAccessoryEnabled"]="m:boolean",["GetCustomBackAccessoryId"]="m:number",["GetCustomBodyTypeScale"]="m:NumberRange",["GetCustomClassicPantsAccessoryEnabled"]="m:boolean",["GetCustomClassicPantsAccessoryId"]="m:number",["GetCustomClassicShirtsAccessoryEnabled"]="m:boolean",["GetCustomClassicShirtsAccessoryId"]="m:number",["GetCustomClassicTShirtsAccessoryEnabled"]="m:boolean",["GetCustomClassicTShirtsAccessoryId"]="m:number",["GetCustomClimbAnimationEnabled"]="m:boolean",["GetCustomClimbAnimationId"]="m:number",["GetCustomClothingMode"]="m:EnumAvatarSettingsCustomClothingMode",["GetCustomDressSkirtAccessoryEnabled"]="m:boolean",["GetCustomDressSkirtAccessoryId"]="m:number",["GetCustomEyebrowEnabled"]="m:boolean",["GetCustomEyebrowId"]="m:number",["GetCustomEyelashEnabled"]="m:boolean",["GetCustomEyelashId"]="m:number",["GetCustomFaceAccessoryEnabled"]="m:boolean",["GetCustomFaceAccessoryId"]="m:number",["GetCustomFaceEnabled"]="m:boolean",["GetCustomFaceId"]="m:number",["GetCustomFallAnimationEnabled"]="m:boolean",["GetCustomFallAnimationId"]="m:number",["GetCustomFrontAccessoryEnabled"]="m:boolean",["GetCustomFrontAccessoryId"]="m:number",["GetCustomHairAccessoryEnabled"]="m:boolean",["GetCustomHairAccessoryId"]="m:number",["GetCustomHeadAccessoryEnabled"]="m:boolean",["GetCustomHeadAccessoryId"]="m:number",["GetCustomHeadEnabled"]="m:boolean",["GetCustomHeadId"]="m:number",["GetCustomHeadScale"]="m:NumberRange",["GetCustomHeight"]="m:NumberRange",["GetCustomHeightScale"]="m:NumberRange",["GetCustomIdleAlt1AnimationEnabled"]="m:boolean",["GetCustomIdleAlt1AnimationId"]="m:number",["GetCustomIdleAnimationEnabled"]="m:boolean",["GetCustomIdleAnimationId"]="m:number",["GetCustomJacketAccessoryEnabled"]="m:boolean",["GetCustomJacketAccessoryId"]="m:number",["GetCustomJumpAnimationEnabled"]="m:boolean",["GetCustomJumpAnimationId"]="m:number",["GetCustomLeftArmEnabled"]="m:boolean",["GetCustomLeftArmId"]="m:number",["GetCustomLeftLegEnabled"]="m:boolean",["GetCustomLeftLegId"]="m:number",["GetCustomLeftShoesAccessoryEnabled"]="m:boolean",["GetCustomLeftShoesAccessoryId"]="m:number",["GetCustomMoodEnabled"]="m:boolean",["GetCustomMoodId"]="m:number",["GetCustomNeckAccessoryEnabled"]="m:boolean",["GetCustomNeckAccessoryId"]="m:number",["GetCustomPantsAccessoryEnabled"]="m:boolean",["GetCustomPantsAccessoryId"]="m:number",["GetCustomProportionsScale"]="m:NumberRange",["GetCustomRightArmEnabled"]="m:boolean",["GetCustomRightArmId"]="m:number",["GetCustomRightLegEnabled"]="m:boolean",["GetCustomRightLegId"]="m:number",["GetCustomRightShoesAccessoryEnabled"]="m:boolean",["GetCustomRightShoesAccessoryId"]="m:number",["GetCustomRunAnimationEnabled"]="m:boolean",["GetCustomRunAnimationId"]="m:number",["GetCustomShirtAccessoryEnabled"]="m:boolean",["GetCustomShirtAccessoryId"]="m:number",["GetCustomShortsAccessoryEnabled"]="m:boolean",["GetCustomShortsAccessoryId"]="m:number",["GetCustomShoulderAccessoryEnabled"]="m:boolean",["GetCustomShoulderAccessoryId"]="m:number",["GetCustomSweaterAccessoryEnabled"]="m:boolean",["GetCustomSweaterAccessoryId"]="m:number",["GetCustomSwimAnimationEnabled"]="m:boolean",["GetCustomSwimAnimationId"]="m:number",["GetCustomSwimIdleAnimationEnabled"]="m:boolean",["GetCustomSwimIdleAnimationId"]="m:number",["GetCustomTShirtAccessoryEnabled"]="m:boolean",["GetCustomTShirtAccessoryId"]="m:number",["GetCustomTorsoEnabled"]="m:boolean",["GetCustomTorsoId"]="m:number",["GetCustomWaistAccessoryEnabled"]="m:boolean",["GetCustomWaistAccessoryId"]="m:number",["GetCustomWalkAnimationEnabled"]="m:boolean",["GetCustomWalkAnimationId"]="m:number",["GetCustomWidthScale"]="m:NumberRange",["GetHitAndTouchDetectionMode"]="m:EnumAvatarSettingsHitAndTouchDetectionMode",["GetRolloutState"]="m:any",["PublishToExperience"]="m:nil",["SetAnimationClipsMode"]="m:nil",["SetAppearanceMode"]="m:nil",["SetAvatarType"]="m:nil",["SetCustomAccessoryMode"]="m:nil",["SetCustomBackAccessoryEnabled"]="m:nil",["SetCustomBackAccessoryId"]="m:nil",["SetCustomBodyTypeScale"]="m:nil",["SetCustomClassicPantsAccessoryEnabled"]="m:nil",["SetCustomClassicPantsAccessoryId"]="m:nil",["SetCustomClassicShirtsAccessoryEnabled"]="m:nil",["SetCustomClassicShirtsAccessoryId"]="m:nil",["SetCustomClassicTShirtsAccessoryEnabled"]="m:nil",["SetCustomClassicTShirtsAccessoryId"]="m:nil",["SetCustomClimbAnimationEnabled"]="m:nil",["SetCustomClimbAnimationId"]="m:nil",["SetCustomClothingMode"]="m:nil",["SetCustomDressSkirtAccessoryEnabled"]="m:nil",["SetCustomDressSkirtAccessoryId"]="m:nil",["SetCustomEyebrowEnabled"]="m:nil",["SetCustomEyebrowId"]="m:nil",["SetCustomEyelashEnabled"]="m:nil",["SetCustomEyelashId"]="m:nil",["SetCustomFaceAccessoryEnabled"]="m:nil",["SetCustomFaceAccessoryId"]="m:nil",["SetCustomFaceEnabled"]="m:nil",["SetCustomFaceId"]="m:nil",["SetCustomFallAnimationEnabled"]="m:nil",["SetCustomFallAnimationId"]="m:nil",["SetCustomFrontAccessoryEnabled"]="m:nil",["SetCustomFrontAccessoryId"]="m:nil",["SetCustomHairAccessoryEnabled"]="m:nil",["SetCustomHairAccessoryId"]="m:nil",["SetCustomHeadAccessoryEnabled"]="m:nil",["SetCustomHeadAccessoryId"]="m:nil",["SetCustomHeadEnabled"]="m:nil",["SetCustomHeadId"]="m:nil",["SetCustomHeadScale"]="m:nil",["SetCustomHeight"]="m:nil",["SetCustomHeightScale"]="m:nil",["SetCustomIdleAlt1AnimationEnabled"]="m:nil",["SetCustomIdleAlt1AnimationId"]="m:nil",["SetCustomIdleAnimationEnabled"]="m:nil",["SetCustomIdleAnimationId"]="m:nil",["SetCustomJacketAccessoryEnabled"]="m:nil",["SetCustomJacketAccessoryId"]="m:nil",["SetCustomJumpAnimationEnabled"]="m:nil",["SetCustomJumpAnimationId"]="m:nil",["SetCustomLeftArmEnabled"]="m:nil",["SetCustomLeftArmId"]="m:nil",["SetCustomLeftLegEnabled"]="m:nil",["SetCustomLeftLegId"]="m:nil",["SetCustomLeftShoesAccessoryEnabled"]="m:nil",["SetCustomLeftShoesAccessoryId"]="m:nil",["SetCustomMoodEnabled"]="m:nil",["SetCustomMoodId"]="m:nil",["SetCustomNeckAccessoryEnabled"]="m:nil",["SetCustomNeckAccessoryId"]="m:nil",["SetCustomPantsAccessoryEnabled"]="m:nil",["SetCustomPantsAccessoryId"]="m:nil",["SetCustomProportionsScale"]="m:nil",["SetCustomRightArmEnabled"]="m:nil",["SetCustomRightArmId"]="m:nil",["SetCustomRightLegEnabled"]="m:nil",["SetCustomRightLegId"]="m:nil",["SetCustomRightShoesAccessoryEnabled"]="m:nil",["SetCustomRightShoesAccessoryId"]="m:nil",["SetCustomRunAnimationEnabled"]="m:nil",["SetCustomRunAnimationId"]="m:nil",["SetCustomShirtAccessoryEnabled"]="m:nil",["SetCustomShirtAccessoryId"]="m:nil",["SetCustomShortsAccessoryEnabled"]="m:nil",["SetCustomShortsAccessoryId"]="m:nil",["SetCustomShoulderAccessoryEnabled"]="m:nil",["SetCustomShoulderAccessoryId"]="m:nil",["SetCustomSweaterAccessoryEnabled"]="m:nil",["SetCustomSweaterAccessoryId"]="m:nil",["SetCustomSwimAnimationEnabled"]="m:nil",["SetCustomSwimAnimationId"]="m:nil",["SetCustomSwimIdleAnimationEnabled"]="m:nil",["SetCustomSwimIdleAnimationId"]="m:nil",["SetCustomTShirtAccessoryEnabled"]="m:nil",["SetCustomTShirtAccessoryId"]="m:nil",["SetCustomTorsoEnabled"]="m:nil",["SetCustomTorsoId"]="m:nil",["SetCustomWaistAccessoryEnabled"]="m:nil",["SetCustomWaistAccessoryId"]="m:nil",["SetCustomWalkAnimationEnabled"]="m:nil",["SetCustomWalkAnimationId"]="m:nil",["SetCustomWidthScale"]="m:nil",["SetHitAndTouchDetectionMode"]="m:nil",["SetRolloutState"]="m:nil"}}
C.types["PlaceStatsService"]={parent="Instance",members={}}
C.types["PlacesService"]={parent="Instance",members={}}
C.types["Plane"]={parent="PlaneConstraint",members={}}
C.types["PlaneConstraint"]={parent="Constraint",members={}}
C.types["Platform"]={parent="Part",members={["RemoteCreateMotor6D"]="e:RBXScriptSignal",["RemoteDestroyMotor6D"]="e:RBXScriptSignal"}}
C.types["PlatformCloudStorageService"]={parent="Instance",members={}}
C.types["PlatformFriendsService"]={parent="Instance",members={}}
C.types["PlatformLibraries"]={parent="Instance",members={}}
C.types["Player"]={parent="Instance",members={["AccountAge"]="p:number",["AddReplicationFocus"]="m:nil",["AgeChecked"]="p:EnumAgeCheckStatus",["AutoJumpEnabled"]="p:boolean",["CameraMaxZoomDistance"]="p:number",["CameraMinZoomDistance"]="p:number",["CameraMode"]="p:EnumCameraMode",["CanLoadCharacterAppearance"]="p:boolean",["Character"]="p:Model",["CharacterAdded"]="e:RBXScriptSignal",["CharacterAppearanceId"]="p:number",["CharacterAppearanceLoaded"]="e:RBXScriptSignal",["CharacterRemoving"]="e:RBXScriptSignal",["Chatted"]="e:RBXScriptSignal",["ClearCachedAvatarAppearance"]="m:nil",["ClearCharacterAppearance"]="m:nil",["DevCameraOcclusionMode"]="p:EnumDevCameraOcclusionMode",["DevComputerCameraMode"]="p:EnumDevComputerCameraMovementMode",["DevComputerMovementMode"]="p:EnumDevComputerMovementMode",["DevEnableMouseLock"]="p:boolean",["DevTouchCameraMode"]="p:EnumDevTouchCameraMovementMode",["DevTouchMovementMode"]="p:EnumDevTouchMovementMode",["DeviceTrustLevel"]="p:EnumPlayerDeviceTrustLevel",["DisplayName"]="p:string",["DistanceFromCharacter"]="m:number",["EmotesLoaded"]="e:RBXScriptSignal",["FollowUserId"]="p:number",["FrustumStreaming"]="p:EnumFrustumStreamingMode",["GameplayPaused"]="p:boolean",["GetCameraState"]="m:?",["GetFriendsInServerAsync"]="m:?",["GetFriendsInUniverseAsync"]="m:?",["GetFriendsOnline"]="m:?",["GetFriendsOnlineAsync"]="m:?",["GetFriendsWhoPlayedAsync"]="m:?",["GetJoinData"]="m:?",["GetMouse"]="m:Mouse",["GetNetworkPing"]="m:number",["GetRankInGroup"]="m:number",["GetRankInGroupAsync"]="m:number",["GetRoleInGroup"]="m:string",["GetRoleInGroupAsync"]="m:string",["HasAppearanceLoaded"]="m:boolean",["HasRobloxSubscription"]="p:boolean",["HasVerifiedBadge"]="p:boolean",["HealthDisplayDistance"]="p:number",["Idled"]="e:RBXScriptSignal",["IsBestFriendsWith"]="m:boolean",["IsFriendsWith"]="m:boolean",["IsFriendsWithAsync"]="m:boolean",["IsInGroup"]="m:boolean",["IsInGroupAsync"]="m:boolean",["IsVerified"]="m:boolean",["Kick"]="m:nil",["LoadBoolean"]="m:boolean",["LoadCharacter"]="m:nil",["LoadCharacterAppearance"]="m:nil",["LoadCharacterAsync"]="m:nil",["LoadCharacterWithAvatarRulesAsync"]="m:nil",["LoadCharacterWithHumanoidDescription"]="m:nil",["LoadCharacterWithHumanoidDescriptionAsync"]="m:nil",["LoadInstance"]="m:Instance",["LoadNumber"]="m:number",["LoadString"]="m:string",["LocaleId"]="p:string",["MembershipType"]="p:EnumMembershipType",["Move"]="m:nil",["NameDisplayDistance"]="p:number",["Neutral"]="p:boolean",["OnTeleport"]="e:RBXScriptSignal",["PartyId"]="p:string",["Presence"]="p:EnumPlayerPresence",["PromptAgeCheck"]="m:nil",["RemoveReplicationFocus"]="m:nil",["ReplicationFocus"]="p:Instance",["RequestStreamAroundAsync"]="m:nil",["RespawnLocation"]="p:SpawnLocation",["SaveBoolean"]="m:nil",["SaveInstance"]="m:nil",["SaveNumber"]="m:nil",["SaveString"]="m:nil",["Team"]="p:Team",["TeamColor"]="p:BrickColor",["User"]="p:User",["UserId"]="p:number",["WaitForDataReady"]="m:boolean",["isFriendsWith"]="m:boolean",["loadBoolean"]="m:boolean",["loadInstance"]="m:Instance",["loadNumber"]="m:number",["loadString"]="m:string",["saveBoolean"]="m:nil",["saveInstance"]="m:nil",["saveNumber"]="m:nil",["saveString"]="m:nil",["waitForDataReady"]="m:boolean"}}
C.types["PlayerData"]={parent="Instance",members={}}
C.types["PlayerDataService"]={parent="Instance",members={}}
C.types["PlayerEmulatorService"]={parent="Instance",members={}}
C.types["PlayerGui"]={parent="BasePlayerGui",members={["CurrentScreenOrientation"]="p:EnumScreenOrientation",["GetTopbarTransparency"]="m:number",["ScreenOrientation"]="p:EnumScreenOrientation",["SelectionImageObject"]="p:GuiObject",["SetTopbarTransparency"]="m:nil"}}
C.types["PlayerHydrationService"]={parent="Instance",members={}}
C.types["PlayerListConfiguration"]={parent="BaseCoreGuiConfiguration",members={["Open"]="p:boolean"}}
C.types["PlayerMouse"]={parent="Mouse",members={}}
C.types["PlayerScripts"]={parent="Instance",members={["ClearComputerCameraMovementModes"]="m:nil",["ClearComputerMovementModes"]="m:nil",["ClearTouchCameraMovementModes"]="m:nil",["ClearTouchMovementModes"]="m:nil",["RegisterComputerCameraMovementMode"]="m:nil",["RegisterComputerMovementMode"]="m:nil",["RegisterTouchCameraMovementMode"]="m:nil",["RegisterTouchMovementMode"]="m:nil"}}
C.types["PlayerViewService"]={parent="Instance",members={["GetDeviceCameraCFrame"]="m:CFrame"}}
C.types["Players"]={parent="Instance",members={["BanAsync"]="m:nil",["BanningEnabled"]="p:boolean",["BubbleChat"]="p:boolean",["CharacterAutoLoads"]="p:boolean",["ClassicChat"]="p:boolean",["CreateHumanoidModelFromDescription"]="m:Model",["CreateHumanoidModelFromDescriptionAsync"]="m:Model",["CreateHumanoidModelFromUserId"]="m:Model",["CreateHumanoidModelFromUserIdAsync"]="m:Model",["GetBanHistoryAsync"]="m:BanHistoryPages",["GetCharacterAppearanceAsync"]="m:Model",["GetCharacterAppearanceInfoAsync"]="m:?",["GetFriendsAsync"]="m:FriendPages",["GetHumanoidDescriptionFromOutfitId"]="m:HumanoidDescription",["GetHumanoidDescriptionFromOutfitIdAsync"]="m:HumanoidDescription",["GetHumanoidDescriptionFromUserId"]="m:HumanoidDescription",["GetHumanoidDescriptionFromUserIdAsync"]="m:HumanoidDescription",["GetNameFromUserIdAsync"]="m:string",["GetPlayerByUserId"]="m:Player",["GetPlayerFromCharacter"]="m:Player",["GetPlayers"]="m:?",["GetProfileConfigurationFromUserIdAsync"]="m:?",["GetUserIdFromNameAsync"]="m:number",["GetUserThumbnailAsync"]="m:?",["LocalPlayer"]="p:Player",["MaxPlayers"]="p:number",["PlayerAdded"]="e:RBXScriptSignal",["PlayerChatted"]="e:RBXScriptSignal",["PlayerMembershipChanged"]="e:RBXScriptSignal",["PlayerRemoving"]="e:RBXScriptSignal",["PreferredPlayers"]="p:number",["RespawnTime"]="p:number",["UnbanAsync"]="m:nil",["UseStrafingAnimations"]="p:boolean",["UserSubscriptionStatusChanged"]="e:RBXScriptSignal",["getPlayers"]="m:?",["playerFromCharacter"]="m:Player",["players"]="m:?"}}
C.types["Plugin"]={parent="Instance",members={["CollisionEnabled"]="p:boolean",["GridSize"]="p:number",["OpenScript"]="m:nil"}}
C.types["PluginAction"]={parent="Instance",members={["ActionId"]="p:string",["AllowBinding"]="p:boolean",["StatusTip"]="p:string",["Text"]="p:string"}}
C.types["PluginCapabilities"]={parent="Instance",members={}}
C.types["PluginConnection"]={parent="Object",members={}}
C.types["PluginConnectionService"]={parent="Instance",members={}}
C.types["PluginDebugService"]={parent="Instance",members={}}
C.types["PluginDragEvent"]={parent="Instance",members={["Data"]="p:string",["MimeType"]="p:string",["Position"]="p:Vector2",["Sender"]="p:string"}}
C.types["PluginGui"]={parent="LayerCollector",members={["BindToClose"]="m:nil",["Title"]="p:string"}}
C.types["PluginGuiService"]={parent="Instance",members={}}
C.types["PluginManagementService"]={parent="Instance",members={}}
C.types["PluginManager"]={parent="Instance",members={}}
C.types["PluginManagerInterface"]={parent="Instance",members={}}
C.types["PluginMenu"]={parent="Instance",members={["Icon"]="p:string",["Title"]="p:string"}}
C.types["PluginMouse"]={parent="Mouse",members={}}
C.types["PluginPolicyService"]={parent="Instance",members={}}
C.types["PluginToolbar"]={parent="Instance",members={["CreateButton"]="m:PluginToolbarButton"}}
C.types["PluginToolbarButton"]={parent="Instance",members={["ClickableWhenViewportHidden"]="p:boolean",["Enabled"]="p:boolean",["Icon"]="p:ContentId"}}
C.types["PointLight"]={parent="Light",members={["Range"]="p:number"}}
C.types["PointsService"]={parent="Instance",members={["AwardPoints"]="m:?",["GetAwardablePoints"]="m:number",["GetGamePointBalance"]="m:number",["GetPointBalance"]="m:number",["PointsAwarded"]="e:RBXScriptSignal"}}
C.types["PolicyService"]={parent="Instance",members={["CanViewBrandProjectAsync"]="m:boolean",["GetPolicyInfoForPlayerAsync"]="m:?"}}
C.types["PopLatencyService"]={parent="Instance",members={}}
C.types["Pose"]={parent="PoseBase",members={["AddSubPose"]="m:nil",["CFrame"]="p:CFrame",["GetSubPoses"]="m:?",["RemoveSubPose"]="m:nil"}}
C.types["PoseBase"]={parent="Instance",members={["EasingDirection"]="p:EnumPoseEasingDirection",["EasingStyle"]="p:EnumPoseEasingStyle",["Weight"]="p:number"}}
C.types["PostEffect"]={parent="Instance",members={["Enabled"]="p:boolean"}}
C.types["Preloaded"]={parent="Instance",members={}}
C.types["PrismaticConstraint"]={parent="SlidingBallConstraint",members={}}
C.types["ProceduralBehaviorSchedulerService"]={parent="Instance",members={}}
C.types["ProceduralModel"]={parent="Model",members={["ForceGeneration"]="m:boolean",["GenerationError"]="p:string",["Generator"]="p:ModuleScript",["Size"]="p:Vector3",["WaitForGenerationAsync"]="m:boolean"}}
C.types["ProcessInstancePhysicsService"]={parent="Instance",members={}}
C.types["ProjectService"]={parent="Instance",members={}}
C.types["ProximityPrompt"]={parent="Instance",members={["ActionText"]="p:string",["AutoLocalize"]="p:boolean",["ClickablePrompt"]="p:boolean",["CollisionGroup"]="p:string",["Enabled"]="p:boolean",["Exclusivity"]="p:EnumProximityPromptExclusivity",["GamepadKeyCode"]="p:EnumKeyCode",["HoldDuration"]="p:number",["IndicatorHidden"]="e:RBXScriptSignal",["IndicatorShown"]="e:RBXScriptSignal",["InputHoldBegin"]="m:nil",["InputHoldEnd"]="m:nil",["KeyboardKeyCode"]="p:EnumKeyCode",["MaxActivationDistance"]="p:number",["MaxIndicatorDistance"]="p:number",["ObjectText"]="p:string",["PromptButtonHoldBegan"]="e:RBXScriptSignal",["PromptButtonHoldEnded"]="e:RBXScriptSignal",["PromptHidden"]="e:RBXScriptSignal",["PromptShown"]="e:RBXScriptSignal",["RequiresLineOfSight"]="p:boolean",["RootLocalizationTable"]="p:LocalizationTable",["Style"]="p:EnumProximityPromptStyle",["TriggerEnded"]="e:RBXScriptSignal",["Triggered"]="e:RBXScriptSignal",["UIOffset"]="p:Vector2"}}
C.types["ProximityPromptService"]={parent="Instance",members={["Enabled"]="p:boolean",["IndicatorHidden"]="e:RBXScriptSignal",["IndicatorShown"]="e:RBXScriptSignal",["MaxIndicatorsVisible"]="p:number",["MaxPromptsVisible"]="p:number",["PromptButtonHoldBegan"]="e:RBXScriptSignal",["PromptButtonHoldEnded"]="e:RBXScriptSignal",["PromptHidden"]="e:RBXScriptSignal",["PromptShown"]="e:RBXScriptSignal",["PromptTriggerEnded"]="e:RBXScriptSignal",["PromptTriggered"]="e:RBXScriptSignal"}}
C.types["PublishService"]={parent="Instance",members={}}
C.types["PyramidHandleAdornment"]={parent="HandleAdornment",members={["DoubleSided"]="p:boolean",["Height"]="p:number",["Shading"]="p:EnumAdornShading",["Sides"]="p:number",["Size"]="p:number"}}
C.types["QWidgetPluginGui"]={parent="PluginGui",members={}}
C.types["QueueMessage"]={parent="Instance",members={["GetValue"]="m:any",["Id"]="p:string",["Key"]="p:string",["PublishedAt"]="p:number"}}
C.types["QueueService"]={parent="Instance",members={["GetStandardQueue"]="m:StandardQueue"}}
C.types["RBXScriptConnection"]={parent=nil,members={["Connected"]="p:boolean",["Disconnect"]="m:nil",["disconnect"]="m:nil"}}
C.types["RTAnimationTracker"]={parent="Instance",members={["Active"]="p:boolean",["EnableFallbackAudioInput"]="p:boolean",["SessionName"]="p:string",["TrackerError"]="e:RBXScriptSignal",["TrackerMode"]="p:EnumTrackerMode",["TrackerPrompt"]="e:RBXScriptSignal",["TrackerType"]="p:EnumTrackerType"}}
C.types["Random"]={parent=nil,members={["Clone"]="m:Random",["NextInteger"]="m:number",["NextNumber"]="m:number",["NextUnitVector"]="m:Vector3",["Shuffle"]="m:?"}}
C.types["Ray"]={parent=nil,members={["ClosestPoint"]="m:Vector3",["Direction"]="p:Vector3",["Distance"]="m:number",["Origin"]="p:Vector3",["Unit"]="p:Ray"}}
C.types["RayValue"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["Value"]="p:Ray"}}
C.types["RaycastParams"]={parent=nil,members={["AddToFilter"]="m:nil",["BruteForceAllSlow"]="p:boolean",["CollisionGroup"]="p:string",["ExcludeInstances"]="p:?",["FilterDescendantsInstances"]="p:?",["FilterType"]="p:EnumRaycastFilterType",["IgnoreWater"]="p:boolean",["IncludeInstances"]="p:?",["RespectCanCollide"]="p:boolean"}}
C.types["RbxAnalyticsService"]={parent="Instance",members={}}
C.types["RealtimeMedia"]={parent="Instance",members={["AudioInputActive"]="p:boolean",["AudioInputRequested"]="e:RBXScriptSignal",["ConnectAsync"]="m:boolean",["Disconnect"]="m:nil",["Disconnected"]="e:RBXScriptSignal",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["IsConnected"]="p:boolean",["IsConnectionWeak"]="p:boolean",["OnMessage"]="e:RBXScriptSignal",["SendMessage"]="m:boolean",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["RecommendationPages"]={parent="Pages",members={}}
C.types["RecommendationService"]={parent="Instance",members={["GenerateItemListAsync"]="m:RecommendationPages",["GetRecommendationItemAsync"]="m:RecommendationItem",["LogActionEvent"]="m:nil",["LogImpressionEvent"]="m:nil",["LogPreferenceEvent"]="m:nil",["RegisterItemAsync"]="m:RegisterRecommendationItemResponse",["RemoveItemAsync"]="m:nil",["UpdateItemAsync"]="m:nil"}}
C.types["Rect"]={parent=nil,members={["Height"]="p:number",["Max"]="p:Vector2",["Min"]="p:Vector2",["Width"]="p:number"}}
C.types["ReflectionMetadata"]={parent="Instance",members={}}
C.types["ReflectionMetadataCallbacks"]={parent="Instance",members={}}
C.types["ReflectionMetadataClass"]={parent="ReflectionMetadataItem",members={["ExplorerImageIndex"]="p:number",["ExplorerOrder"]="p:number",["Insertable"]="p:boolean",["PreferredParent"]="p:string"}}
C.types["ReflectionMetadataClasses"]={parent="Instance",members={}}
C.types["ReflectionMetadataEnum"]={parent="ReflectionMetadataItem",members={}}
C.types["ReflectionMetadataEnumItem"]={parent="ReflectionMetadataItem",members={}}
C.types["ReflectionMetadataEnums"]={parent="Instance",members={}}
C.types["ReflectionMetadataEvents"]={parent="Instance",members={}}
C.types["ReflectionMetadataFunctions"]={parent="Instance",members={}}
C.types["ReflectionMetadataItem"]={parent="Instance",members={["Browsable"]="p:boolean",["ClassCategory"]="p:string",["ClientOnly"]="p:boolean",["Constraint"]="p:string",["Deprecated"]="p:boolean",["EditingDisabled"]="p:boolean",["EditorType"]="p:string",["FFlag"]="p:string",["IsBackend"]="p:boolean",["PropertyOrder"]="p:number",["ScriptContext"]="p:string",["ServerOnly"]="p:boolean",["SliderScaling"]="p:string",["UIMaximum"]="p:number",["UIMinimum"]="p:number",["UINumTicks"]="p:number"}}
C.types["ReflectionMetadataMember"]={parent="ReflectionMetadataItem",members={}}
C.types["ReflectionMetadataProperties"]={parent="Instance",members={}}
C.types["ReflectionMetadataYieldFunctions"]={parent="Instance",members={}}
C.types["ReflectionService"]={parent="Instance",members={["GetClass"]="m:ReflectedClassOrNil",["GetClasses"]="m:ReflectedClasses",["GetEventsOfClass"]="m:?",["GetMethodsOfClass"]="m:?",["GetPropertiesOfClass"]="m:ReflectedProperties"}}
C.types["Region3"]={parent=nil,members={["CFrame"]="p:CFrame",["ExpandToGrid"]="m:Region3",["Size"]="p:Vector3"}}
C.types["Region3int16"]={parent=nil,members={["Max"]="p:Vector3int16",["Min"]="p:Vector3int16"}}
C.types["RelativeGui"]={parent="GuiObject",members={}}
C.types["RemoteCommandService"]={parent="Instance",members={["GetExecutingPlayer"]="m:Player",["GetReceivedUpdateSignal"]="m:RBXScriptSignal",["GetStoppingSignal"]="m:RBXScriptSignal",["SendUpdate"]="m:nil"}}
C.types["RemoteCursorService"]={parent="Instance",members={}}
C.types["RemoteDebuggerServer"]={parent="Instance",members={}}
C.types["RemoteEvent"]={parent="BaseRemoteEvent",members={["FireAllClients"]="m:?",["FireClient"]="m:?",["FireServer"]="m:?",["OnClientEvent"]="e:RBXScriptSignal",["OnServerEvent"]="e:RBXScriptSignal"}}
C.types["RemoteFunction"]={parent="Instance",members={["InvokeClient"]="m:?",["InvokeServer"]="m:?",["OnClientInvoke"]="p:?",["OnServerInvoke"]="p:?",["RemoteOnInvokeClient"]="e:RBXScriptSignal",["RemoteOnInvokeError"]="e:RBXScriptSignal",["RemoteOnInvokeServer"]="e:RBXScriptSignal",["RemoteOnInvokeSuccess"]="e:RBXScriptSignal"}}
C.types["RenderSettings"]={parent="Instance",members={}}
C.types["RenderingTest"]={parent="Instance",members={["CFrame"]="p:CFrame",["ComparisonDiffThreshold"]="p:number",["ComparisonMethod"]="p:EnumRenderingTestComparisonMethod",["ComparisonPsnrThreshold"]="p:number",["Description"]="p:string",["FieldOfView"]="p:number",["Orientation"]="p:Vector3",["PerfTest"]="p:boolean",["Position"]="p:Vector3",["QualityAuto"]="p:boolean",["QualityLevel"]="p:number",["RenderdocTriggerCapture"]="m:nil",["RenderingTestFrameCount"]="p:number",["ShouldSkip"]="p:boolean",["TestFramesCountdownAboutToStart"]="e:RBXScriptSignal",["Ticket"]="p:string",["Timeout"]="p:number"}}
C.types["ReplicatedFirst"]={parent="Instance",members={["RemoveDefaultLoadingScreen"]="m:nil"}}
C.types["ReplicatedStorage"]={parent="Instance",members={}}
C.types["RequestOrchestratorService"]={parent="Instance",members={}}
C.types["ReverbSoundEffect"]={parent="SoundEffect",members={["DecayTime"]="p:number",["Density"]="p:number",["Diffusion"]="p:number",["DryLevel"]="p:number",["WetLevel"]="p:number"}}
C.types["RibbonNotificationService"]={parent="Instance",members={}}
C.types["RigidConstraint"]={parent="Constraint",members={}}
C.types["RobloxPluginGuiService"]={parent="Instance",members={}}
C.types["RobloxReplicatedStorage"]={parent="Instance",members={}}
C.types["RobloxSerializableInstance"]={parent="Instance",members={}}
C.types["RobloxServerStorage"]={parent="Instance",members={}}
C.types["RocketPropulsion"]={parent="BodyMover",members={["Abort"]="m:nil",["CartoonFactor"]="p:number",["Fire"]="m:nil",["MaxSpeed"]="p:number",["MaxThrust"]="p:number",["MaxTorque"]="p:Vector3",["ReachedTarget"]="e:RBXScriptSignal",["Target"]="p:BasePart",["TargetOffset"]="p:Vector3",["TargetRadius"]="p:number",["ThrustD"]="p:number",["ThrustP"]="p:number",["TurnD"]="p:number",["TurnP"]="p:number",["fire"]="m:nil"}}
C.types["RodConstraint"]={parent="Constraint",members={["CurrentDistance"]="p:number",["Length"]="p:number",["LimitAngle0"]="p:number",["LimitAngle1"]="p:number",["LimitsEnabled"]="p:boolean",["Thickness"]="p:number"}}
C.types["RolloutValidation"]={parent="Instance",members={}}
C.types["RolloutValidationService"]={parent="Instance",members={}}
C.types["RomarkRbxAnalyticsService"]={parent="Instance",members={}}
C.types["RomarkService"]={parent="Instance",members={["EndRemoteRomarkTest"]="m:nil"}}
C.types["RootImportData"]={parent="BaseImportData",members={["AddModelToInventory"]="p:boolean",["Anchored"]="p:boolean",["AnimationIdForRestPose"]="p:number",["ExistingPackageId"]="p:string",["FileDimensions"]="p:Vector3",["ImportAsModelAsset"]="p:boolean",["ImportAsPackage"]="p:boolean",["InsertInWorkspace"]="p:boolean",["InsertWithScenePosition"]="p:boolean",["InvertNegativeFaces"]="p:boolean",["KeepZeroInfluenceBones"]="p:boolean",["MergeMeshes"]="p:boolean",["PhysicalConstraintType"]="p:EnumPhysicalConstraintType",["PolygonCount"]="p:number",["PreferredUploadId"]="p:number",["RestPose"]="p:EnumRestPose",["RigScale"]="p:EnumRigScale",["RigType"]="p:EnumRigType",["RigVisualization"]="p:boolean",["ScaleFactor"]="p:number",["ScaleUnit"]="p:EnumMeshScaleUnit",["UseSceneOriginAsPivot"]="p:boolean",["UsesCages"]="p:boolean",["VersionedAssetId"]="p:number",["WorldForward"]="p:EnumNormalId",["WorldUp"]="p:EnumNormalId"}}
C.types["RopeConstraint"]={parent="Constraint",members={["CurrentDistance"]="p:number",["Length"]="p:number",["Restitution"]="p:number",["Thickness"]="p:number",["WinchEnabled"]="p:boolean",["WinchForce"]="p:number",["WinchResponsiveness"]="p:number",["WinchSpeed"]="p:number",["WinchTarget"]="p:number"}}
C.types["Rotate"]={parent="JointInstance",members={}}
C.types["RotateP"]={parent="DynamicRotate",members={}}
C.types["RotateV"]={parent="DynamicRotate",members={}}
C.types["RotationCurve"]={parent="Instance",members={["GetKeyAtIndex"]="m:RotationCurveKey",["GetKeyIndicesAtTime"]="m:?",["GetKeys"]="m:?",["GetValueAtTime"]="m:CFrame",["InsertKey"]="m:?",["Length"]="p:number",["RemoveKeyAtIndex"]="m:number",["SetKeys"]="m:number"}}
C.types["RotationCurveKey"]={parent=nil,members={["Interpolation"]="p:EnumKeyInterpolationMode",["LeftTangent"]="p:number",["RightTangent"]="p:number",["Time"]="p:number",["Value"]="p:CFrame"}}
C.types["RtMessagingService"]={parent="Instance",members={}}
C.types["RunService"]={parent="Instance",members={["BindToAnimation"]="m:RBXScriptConnection",["BindToAnimationParallel"]="m:RBXScriptConnection",["BindToRenderStep"]="m:?",["BindToSimulation"]="m:RBXScriptConnection",["BindToSimulationParallel"]="m:RBXScriptConnection",["FrameNumber"]="p:number",["GetPredictionStatus"]="m:EnumPredictionStatus",["Heartbeat"]="e:RBXScriptSignal",["IsClient"]="m:boolean",["IsEdit"]="m:boolean",["IsResimulating"]="m:boolean",["IsRunMode"]="m:boolean",["IsRunning"]="m:boolean",["IsServer"]="m:boolean",["IsStudio"]="m:boolean",["Misprediction"]="e:RBXScriptSignal",["PostSimulation"]="e:RBXScriptSignal",["PreAnimation"]="e:RBXScriptSignal",["PreRender"]="e:RBXScriptSignal",["PreSimulation"]="e:RBXScriptSignal",["RenderStepped"]="e:RBXScriptSignal",["Rollback"]="e:RBXScriptSignal",["RunState"]="p:EnumRunState",["SetPredictionMode"]="m:nil",["Stepped"]="e:RBXScriptSignal",["UnbindFromRenderStep"]="m:nil"}}
C.types["RunningAverageItemDouble"]={parent="StatsItem",members={}}
C.types["RunningAverageItemInt"]={parent="StatsItem",members={}}
C.types["RunningAverageTimeIntervalItem"]={parent="StatsItem",members={}}
C.types["RuntimeContentService"]={parent="Instance",members={["RuntimeContentFail"]="e:RBXScriptSignal",["RuntimeContentQuery"]="e:RBXScriptSignal",["RuntimeContentShare"]="e:RBXScriptSignal"}}
C.types["RuntimeScriptService"]={parent="Instance",members={}}
C.types["SafetyService"]={parent="Instance",members={}}
C.types["SceneAnalysisService"]={parent="Instance",members={["GetAnimationMemoryAsync"]="m:?",["GetAudioMemoryAsync"]="m:?",["GetCollisionGeometryMemoryAsync"]="m:?",["GetInstanceCompositionAsync"]="m:?",["GetScriptMemoryAsync"]="m:?",["GetTriangleCompositionAsync"]="m:?",["GetUnparentedInstancesAsync"]="m:?"}}
C.types["SceneSnapshot"]={parent="Object",members={}}
C.types["ScreenGui"]={parent="LayerCollector",members={["ClipToDeviceSafeArea"]="p:boolean",["DisplayOrder"]="p:number",["IgnoreGuiInset"]="p:boolean",["SafeAreaCompatibility"]="p:EnumSafeAreaCompatibility",["ScreenInsets"]="p:EnumScreenInsets"}}
C.types["ScreenshotCapture"]={parent="Capture",members={}}
C.types["ScreenshotHud"]={parent="Instance",members={["CameraButtonIcon"]="p:ContentId",["CameraButtonIconContent"]="p:Content",["CameraButtonPosition"]="p:UDim2",["CloseButtonPosition"]="p:UDim2",["CloseWhenScreenshotTaken"]="p:boolean",["HideCoreGuiForCaptures"]="p:boolean",["HidePlayerGuiForCaptures"]="p:boolean",["Visible"]="p:boolean"}}
C.types["Script"]={parent="BaseScript",members={["Source"]="p:ProtectedString"}}
C.types["ScriptBuilder"]={parent="Instance",members={}}
C.types["ScriptChangeService"]={parent="Instance",members={}}
C.types["ScriptCloneWatcher"]={parent="Instance",members={}}
C.types["ScriptCloneWatcherHelper"]={parent="Instance",members={}}
C.types["ScriptCommitService"]={parent="Instance",members={}}
C.types["ScriptContext"]={parent="Instance",members={["EnableCoverage"]="m:nil",["Error"]="e:RBXScriptSignal",["GetCoverageStats"]="m:?"}}
C.types["ScriptDebugger"]={parent="Instance",members={["AddWatch"]="m:Instance",["BreakpointAdded"]="e:RBXScriptSignal",["BreakpointRemoved"]="e:RBXScriptSignal",["CurrentLine"]="p:number",["EncounteredBreak"]="e:RBXScriptSignal",["GetBreakpoints"]="m:?",["GetGlobals"]="m:?",["GetLocals"]="m:?",["GetStack"]="m:?",["GetUpvalues"]="m:?",["GetWatchValue"]="m:any",["GetWatches"]="m:?",["IsDebugging"]="p:boolean",["IsPaused"]="p:boolean",["Resuming"]="e:RBXScriptSignal",["Script"]="p:Instance",["SetBreakpoint"]="m:Instance",["SetGlobal"]="m:nil",["SetLocal"]="m:nil",["SetUpvalue"]="m:nil",["WatchAdded"]="e:RBXScriptSignal",["WatchRemoved"]="e:RBXScriptSignal"}}
C.types["ScriptDebuggerService"]={parent="Instance",members={}}
C.types["ScriptDiagnosticsService"]={parent="Instance",members={}}
C.types["ScriptDocument"]={parent="Instance",members={}}
C.types["ScriptEditorService"]={parent="Instance",members={}}
C.types["ScriptProfilerService"]={parent="Instance",members={}}
C.types["ScriptRegistrationService"]={parent="Instance",members={}}
C.types["ScriptRuntime"]={parent="Instance",members={}}
C.types["ScriptScannerService"]={parent="Instance",members={}}
C.types["ScriptService"]={parent="Instance",members={["ResolveModulePath"]="m:Instance"}}
C.types["ScrollingFrame"]={parent="GuiObject",members={["AbsoluteCanvasSize"]="p:Vector2",["AbsoluteWindowSize"]="p:Vector2",["AutomaticCanvasSize"]="p:EnumAutomaticSize",["BottomImage"]="p:ContentId",["BottomImageContent"]="p:Content",["CanvasPosition"]="p:Vector2",["CanvasSize"]="p:UDim2",["ElasticBehavior"]="p:EnumElasticBehavior",["GetScrollVelocity"]="m:Vector2",["HorizontalScrollBarInset"]="p:EnumScrollBarInset",["MidImage"]="p:ContentId",["MidImageContent"]="p:Content",["ResetScrollVelocity"]="m:nil",["ScrollBarImageColor3"]="p:Color3",["ScrollBarImageTransparency"]="p:number",["ScrollBarThickness"]="p:number",["ScrollingDirection"]="p:EnumScrollingDirection",["ScrollingEnabled"]="p:boolean",["TopImage"]="p:ContentId",["TopImageContent"]="p:Content",["VerticalScrollBarInset"]="p:EnumScrollBarInset",["VerticalScrollBarPosition"]="p:EnumVerticalScrollBarPosition"}}
C.types["Seat"]={parent="Part",members={["Disabled"]="p:boolean",["Occupant"]="p:Humanoid",["RemoteCreateSeatWeld"]="e:RBXScriptSignal",["RemoteDestroySeatWeld"]="e:RBXScriptSignal",["Sit"]="m:nil"}}
C.types["Secret"]={parent=nil,members={["AddPrefix"]="m:Secret",["AddSuffix"]="m:Secret"}}
C.types["SecurityCapabilities"]={parent=nil,members={["Add"]="m:SecurityCapabilities",["Contains"]="m:SecurityCapabilities",["Remove"]="m:SecurityCapabilities"}}
C.types["Selection"]={parent="Instance",members={["SelectionChanged"]="e:RBXScriptSignal",["SelectionThickness"]="p:number"}}
C.types["SelectionBox"]={parent="InstanceAdornment",members={["LineThickness"]="p:number",["SurfaceColor3"]="p:Color3",["SurfaceTransparency"]="p:number"}}
C.types["SelectionHighlightManager"]={parent="Instance",members={}}
C.types["SelectionLasso"]={parent="GuiBase3d",members={["Humanoid"]="p:Humanoid"}}
C.types["SelectionPartLasso"]={parent="SelectionLasso",members={["Part"]="p:BasePart"}}
C.types["SelectionPointLasso"]={parent="SelectionLasso",members={["Point"]="p:Vector3"}}
C.types["SelectionSphere"]={parent="PVAdornment",members={["SurfaceColor3"]="p:Color3",["SurfaceTransparency"]="p:number"}}
C.types["SelfViewConfiguration"]={parent="BaseCoreGuiConfiguration",members={["Open"]="p:boolean"}}
C.types["SensorBase"]={parent="Instance",members={["OnSensorOutputChanged"]="e:RBXScriptSignal",["Sense"]="m:nil",["UpdateType"]="p:EnumSensorUpdateType"}}
C.types["SerializationService"]={parent="Instance",members={["DeserializeInstancesAsync"]="m:?",["DeserializeValue"]="m:any",["SerializeInstancesAsync"]="m:buffer",["SerializeValue"]="m:buffer"}}
C.types["ServerReplicator"]={parent="NetworkReplicator",members={}}
C.types["ServerScriptService"]={parent="Instance",members={}}
C.types["ServerStorage"]={parent="Instance",members={}}
C.types["ServiceProvider"]={parent="Instance",members={["Close"]="e:RBXScriptSignal",["FindService"]="m:Instance",["GetService"]="m:Instance",["ServiceAdded"]="e:RBXScriptSignal",["ServiceRemoving"]="e:RBXScriptSignal",["getService"]="m:Instance",["service"]="m:Instance"}}
C.types["ServiceVisibilityService"]={parent="Instance",members={}}
C.types["SessionCheckService"]={parent="Instance",members={}}
C.types["SessionService"]={parent="Instance",members={}}
C.types["SessionStorage"]={parent="Instance",members={}}
C.types["SharedTable"]={parent=nil,members={}}
C.types["SharedTableRegistry"]={parent="Instance",members={["GetSharedTable"]="m:SharedTable",["SetSharedTable"]="m:nil"}}
C.types["Shirt"]={parent="Clothing",members={["ShirtTemplate"]="p:ContentId",["ShirtTemplateContent"]="p:Content"}}
C.types["ShirtGraphic"]={parent="CharacterAppearance",members={["Color3"]="p:Color3",["Graphic"]="p:ContentId",["TextureContent"]="p:Content"}}
C.types["SkateboardController"]={parent="Controller",members={["AxisChanged"]="e:RBXScriptSignal",["Steer"]="p:number",["Throttle"]="p:number"}}
C.types["SkateboardPlatform"]={parent="Part",members={["ApplySpecificImpulse"]="m:nil",["Controller"]="p:SkateboardController",["ControllingHumanoid"]="p:Humanoid",["Equipped"]="e:RBXScriptSignal",["MoveStateChanged"]="e:RBXScriptSignal",["RemoteCreateMotor6D"]="e:RBXScriptSignal",["RemoteDestroyMotor6D"]="e:RBXScriptSignal",["Steer"]="p:number",["StickyWheels"]="p:boolean",["Throttle"]="p:number",["Unequipped"]="e:RBXScriptSignal"}}
C.types["Skin"]={parent="CharacterAppearance",members={["SkinColor"]="p:BrickColor"}}
C.types["Sky"]={parent="Instance",members={["CelestialBodiesShown"]="p:boolean",["MoonAngularSize"]="p:number",["MoonTextureContent"]="p:Content",["MoonTextureId"]="p:ContentId",["SkyboxBackContent"]="p:Content",["SkyboxBk"]="p:ContentId",["SkyboxDn"]="p:ContentId",["SkyboxDownContent"]="p:Content",["SkyboxFrontContent"]="p:Content",["SkyboxFt"]="p:ContentId",["SkyboxLeftContent"]="p:Content",["SkyboxLf"]="p:ContentId",["SkyboxOrientation"]="p:Vector3",["SkyboxRightContent"]="p:Content",["SkyboxRt"]="p:ContentId",["SkyboxUp"]="p:ContentId",["SkyboxUpContent"]="p:Content",["StarCount"]="p:number",["SunAngularSize"]="p:number",["SunTextureContent"]="p:Content",["SunTextureId"]="p:ContentId"}}
C.types["SlidingBallConstraint"]={parent="Constraint",members={["ActuatorType"]="p:EnumActuatorType",["CurrentPosition"]="p:number",["LimitsEnabled"]="p:boolean",["LinearResponsiveness"]="p:number",["LowerLimit"]="p:number",["MotorMaxAcceleration"]="p:number",["MotorMaxForce"]="p:number",["Restitution"]="p:number",["ServoMaxForce"]="p:number",["Size"]="p:number",["Speed"]="p:number",["TargetPosition"]="p:number",["UpperLimit"]="p:number",["Velocity"]="p:number"}}
C.types["SlimAnimationDataEntity"]={parent="Instance",members={}}
C.types["SlimAnimationReplicationService"]={parent="Instance",members={}}
C.types["SlimContentProvider"]={parent="CacheableContentProvider",members={}}
C.types["SlimDebugSettings"]={parent="Instance",members={}}
C.types["SlimReplicationService"]={parent="Instance",members={}}
C.types["SlimService"]={parent="Instance",members={}}
C.types["Smoke"]={parent="Instance",members={["Color"]="p:Color3",["Enabled"]="p:boolean",["LocalTransparencyModifier"]="p:number",["Opacity"]="p:number",["RiseVelocity"]="p:number",["Size"]="p:number",["TimeScale"]="p:number"}}
C.types["SmoothVoxelsUpgraderService"]={parent="Instance",members={}}
C.types["Snap"]={parent="JointInstance",members={}}
C.types["SocialService"]={parent="Instance",members={["CanSendCallInviteAsync"]="m:boolean",["CanSendGameInviteAsync"]="m:boolean",["GameInvitePromptClosed"]="e:RBXScriptSignal",["GetEventRsvpStatusAsync"]="m:EnumRsvpStatus",["GetExperienceEventAsync"]="m:?",["GetPartyAsync"]="m:?",["GetPlayersByPartyId"]="m:?",["GetUpcomingExperienceEventsAsync"]="m:?",["HideSelfView"]="m:nil",["PromptFeedbackSubmissionAsync"]="m:nil",["PromptGameInvite"]="m:nil",["PromptLinkSharing"]="m:?",["PromptLinkSharingAsync"]="m:?",["PromptPhoneBook"]="m:nil",["PromptRateExperienceAsync"]="m:EnumExperienceRatingResult",["PromptRsvpToEventAsync"]="m:EnumRsvpStatus",["ShareSheetClosed"]="e:RBXScriptSignal",["ShowSelfView"]="m:nil"}}
C.types["SolidModelContentProvider"]={parent="CacheableContentProvider",members={}}
C.types["Sound"]={parent="Instance",members={["AcousticSimulationEnabled"]="p:boolean",["AudioContent"]="p:Content",["DidLoop"]="e:RBXScriptSignal",["Ended"]="e:RBXScriptSignal",["IsLoaded"]="p:boolean",["IsPaused"]="p:boolean",["IsPlaying"]="p:boolean",["Loaded"]="e:RBXScriptSignal",["LoopRegion"]="p:NumberRange",["Looped"]="p:boolean",["Pause"]="m:nil",["Paused"]="e:RBXScriptSignal",["Play"]="m:nil",["PlayOnRemove"]="p:boolean",["PlaybackLoudness"]="p:number",["PlaybackRegion"]="p:NumberRange",["PlaybackRegionsEnabled"]="p:boolean",["PlaybackSpeed"]="p:number",["Played"]="e:RBXScriptSignal",["Playing"]="p:boolean",["Resume"]="m:nil",["Resumed"]="e:RBXScriptSignal",["RollOffMaxDistance"]="p:number",["RollOffMinDistance"]="p:number",["RollOffMode"]="p:EnumRollOffMode",["SoundGroup"]="p:SoundGroup",["SoundId"]="p:ContentId",["Stop"]="m:nil",["Stopped"]="e:RBXScriptSignal",["TimeLength"]="p:number",["TimePosition"]="p:number",["Volume"]="p:number",["pause"]="m:nil",["play"]="m:nil",["stop"]="m:nil"}}
C.types["SoundEffect"]={parent="Instance",members={["Enabled"]="p:boolean",["Priority"]="p:number"}}
C.types["SoundGroup"]={parent="Instance",members={["Volume"]="p:number"}}
C.types["SoundService"]={parent="Instance",members={["AcousticSimulationEnabled"]="p:boolean",["AmbientReverb"]="p:EnumReverbType",["CharacterSoundsUseNewApi"]="p:EnumRolloutState",["DefaultListenerLocation"]="p:EnumListenerLocation",["DiffractionEnabled"]="p:boolean",["DistanceFactor"]="p:number",["DopplerScale"]="p:number",["GetInputDevice"]="m:?",["GetListener"]="m:?",["GetMixerTime"]="m:number",["ListenerCFrame"]="p:CFrame",["ListenerObject"]="p:Instance",["ListenerType"]="p:EnumListenerType",["OcclusionEnabled"]="p:boolean",["PlayLocalSound"]="m:nil",["RespectFilteringEnabled"]="p:boolean",["ReverbEnabled"]="p:boolean",["RolloffScale"]="p:number",["SetInputDevice"]="m:nil",["SetListener"]="m:nil"}}
C.types["SoundShimService"]={parent="Instance",members={}}
C.types["Sparkles"]={parent="Instance",members={["Color"]="p:Color3",["Enabled"]="p:boolean",["LocalTransparencyModifier"]="p:number",["SparkleColor"]="p:Color3",["TimeScale"]="p:number"}}
C.types["SpawnLocation"]={parent="Part",members={["AllowTeamChangeOnTouch"]="p:boolean",["Duration"]="p:number",["Enabled"]="p:boolean",["Neutral"]="p:boolean",["TeamColor"]="p:BrickColor"}}
C.types["SpawnerService"]={parent="Instance",members={}}
C.types["SpecialMesh"]={parent="FileMesh",members={["MeshType"]="p:EnumMeshType"}}
C.types["SphereHandleAdornment"]={parent="HandleAdornment",members={["DoubleSided"]="p:boolean",["Radius"]="p:number",["Shading"]="p:EnumAdornShading"}}
C.types["SpotLight"]={parent="Light",members={["Angle"]="p:number",["Face"]="p:EnumNormalId",["Range"]="p:number"}}
C.types["SpringConstraint"]={parent="Constraint",members={["Coils"]="p:number",["CurrentLength"]="p:number",["Damping"]="p:number",["FreeLength"]="p:number",["LimitsEnabled"]="p:boolean",["MaxForce"]="p:number",["MaxLength"]="p:number",["MinLength"]="p:number",["Radius"]="p:number",["Stiffness"]="p:number",["Thickness"]="p:number"}}
C.types["StackFrame"]={parent="Instance",members={}}
C.types["StandalonePluginScripts"]={parent="Instance",members={}}
C.types["StandardPages"]={parent="Pages",members={}}
C.types["StandardQueue"]={parent="Instance",members={["BatchCommitAsync"]="m:nil",["PublishAsync"]="m:nil",["SubscribeAsync"]="m:RBXScriptConnection"}}
C.types["StartPageService"]={parent="Instance",members={}}
C.types["StarterCharacterScripts"]={parent="StarterPlayerScripts",members={}}
C.types["StarterGear"]={parent="Instance",members={["Loaded"]="p:boolean"}}
C.types["StarterGui"]={parent="BasePlayerGui",members={["GetCore"]="m:any",["GetCoreGuiEnabled"]="m:boolean",["InteractionMode"]="p:EnumUIInteractionMode",["ScreenOrientation"]="p:EnumScreenOrientation",["SetCore"]="m:nil",["SetCoreGuiEnabled"]="m:nil",["ShowDevelopmentGui"]="p:boolean"}}
C.types["StarterPack"]={parent="Instance",members={}}
C.types["StarterPlayer"]={parent="Instance",members={["AllowCustomAnimations"]="p:boolean",["AutoJumpEnabled"]="p:boolean",["CameraMaxZoomDistance"]="p:number",["CameraMinZoomDistance"]="p:number",["CameraMode"]="p:EnumCameraMode",["CharacterBreakJointsOnDeath"]="p:boolean",["CharacterJumpHeight"]="p:number",["CharacterJumpPower"]="p:number",["CharacterMaxSlopeAngle"]="p:number",["CharacterUseJumpPower"]="p:boolean",["CharacterWalkSpeed"]="p:number",["ClassicDeath"]="p:boolean",["CreateDefaultPlayerModule"]="p:boolean",["DevCameraOcclusionMode"]="p:EnumDevCameraOcclusionMode",["DevComputerCameraMovementMode"]="p:EnumDevComputerCameraMovementMode",["DevComputerMovementMode"]="p:EnumDevComputerMovementMode",["DevTouchCameraMovementMode"]="p:EnumDevTouchCameraMovementMode",["DevTouchMovementMode"]="p:EnumDevTouchMovementMode",["EnableMouseLockOption"]="p:boolean",["GetLoadCharacterLayeredClothing"]="m:EnumLoadCharacterLayeredClothing",["HealthDisplayDistance"]="p:number",["LoadCharacterAppearance"]="p:boolean",["LuaCharacterController"]="p:EnumCharacterControlMode",["NameDisplayDistance"]="p:number",["PlaceAvatarRules"]="p:Instance",["SetLoadCharacterLayeredClothing"]="m:nil",["UserEmotesEnabled"]="p:boolean"}}
C.types["StarterPlayerScripts"]={parent="Instance",members={}}
C.types["StartupMessageService"]={parent="Instance",members={}}
C.types["StateMachineDefinition"]={parent="Instance",members={}}
C.types["StateMachineTransitionDefinition"]={parent="Instance",members={["From"]="p:Instance",["Priority"]="p:number",["To"]="p:Instance",["TransitionId"]="p:string"}}
C.types["Stats"]={parent="Instance",members={["ContactsCount"]="p:number",["DataReceiveKbps"]="p:number",["DataSendKbps"]="p:number",["FrameTime"]="p:number",["GetHarmonyQualityLevel"]="m:number",["GetMemoryCategoryNames"]="m:?",["GetMemoryUsageMbAllCategories"]="m:?",["GetMemoryUsageMbAllCategoriesFiltered"]="m:?",["GetMemoryUsageMbFiltered"]="m:number",["GetMemoryUsageMbForTag"]="m:number",["GetTotalMemoryUsageMb"]="m:number",["HeartbeatTime"]="p:number",["InstanceCount"]="p:number",["MemoryTrackingEnabled"]="p:boolean",["MovingPrimitivesCount"]="p:number",["PhysicsReceiveKbps"]="p:number",["PhysicsSendKbps"]="p:number",["PhysicsStepTime"]="p:number",["PrimitivesCount"]="p:number",["RenderCPUFrameTime"]="p:number",["RenderGPUFrameTime"]="p:number",["ResetHarmonyMemoryTarget"]="m:nil",["SceneDrawcallCount"]="p:number",["SceneTriangleCount"]="p:number",["SetHarmonyMemoryTarget"]="m:nil",["ShadowsDrawcallCount"]="p:number",["ShadowsTriangleCount"]="p:number",["UI2DDrawcallCount"]="p:number",["UI2DTriangleCount"]="p:number",["UI3DDrawcallCount"]="p:number",["UI3DTriangleCount"]="p:number"}}
C.types["StatsItem"]={parent="Instance",members={}}
C.types["Status"]={parent="Model",members={}}
C.types["StopWatchReporter"]={parent="Instance",members={}}
C.types["StringValue"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["Value"]="p:string"}}
C.types["Studio"]={parent="Instance",members={["LocalAssetsFolder"]="p:QDir",["Theme"]="p:StudioTheme"}}
C.types["StudioActionOverride"]={parent="Object",members={}}
C.types["StudioAssetService"]={parent="Instance",members={}}
C.types["StudioAttachment"]={parent="Instance",members={["AutoHideParent"]="p:boolean",["IsArrowVisible"]="p:boolean",["Offset"]="p:Vector2",["SourceAnchorPoint"]="p:Vector2",["TargetAnchorPoint"]="p:Vector2"}}
C.types["StudioCallout"]={parent="Instance",members={}}
C.types["StudioCameraService"]={parent="Instance",members={}}
C.types["StudioCaptureService"]={parent="Instance",members={}}
C.types["StudioData"]={parent="Instance",members={}}
C.types["StudioDeviceEmulatorService"]={parent="Instance",members={}}
C.types["StudioDeviceSimulatorService"]={parent="Instance",members={["GetSimulatorStateAsync"]="m:?",["SetSimulatorControlAsync"]="m:nil"}}
C.types["StudioObjectBase"]={parent="Instance",members={}}
C.types["StudioPublishService"]={parent="Instance",members={}}
C.types["StudioScreenshotCapture"]={parent="Instance",members={}}
C.types["StudioScriptDebugEventListener"]={parent="Instance",members={}}
C.types["StudioSdkService"]={parent="Instance",members={}}
C.types["StudioService"]={parent="Instance",members={["ActiveScript"]="p:Instance",["DraggerSolveConstraints"]="p:boolean",["GizmoRaycast"]="m:?",["GridSize"]="p:number",["RotateIncrement"]="p:number",["ShowConstraintDetails"]="p:boolean",["StudioLocaleId"]="p:string",["UseLocalSpace"]="p:boolean"}}
C.types["StudioTestService"]={parent="Instance",members={["AddPlayers"]="m:nil",["CanLeaveTest"]="m:boolean",["EndTest"]="m:nil",["GetTestArgs"]="m:any",["LeaveTest"]="m:nil"}}
C.types["StudioTheme"]={parent="Instance",members={}}
C.types["StudioUserService"]={parent="Instance",members={}}
C.types["StudioWidget"]={parent="StudioObjectBase",members={}}
C.types["StudioWidgetsService"]={parent="Instance",members={}}
C.types["StyleBase"]={parent="Instance",members={["GetStyleRules"]="m:?",["InsertStyleRule"]="m:nil",["SetStyleRules"]="m:nil",["StyleRulesChanged"]="e:RBXScriptSignal"}}
C.types["StyleDerive"]={parent="Instance",members={["Priority"]="p:number",["StyleSheet"]="p:StyleSheet"}}
C.types["StyleLink"]={parent="Instance",members={["StyleSheet"]="p:StyleSheet"}}
C.types["StyleQuery"]={parent="Instance",members={["GetCondition"]="m:any",["GetConditions"]="m:?",["IsActive"]="p:boolean",["SetCondition"]="m:nil",["SetConditions"]="m:nil"}}
C.types["StyleRule"]={parent="StyleBase",members={["GetDefaultPropertyTransition"]="m:any",["GetProperties"]="m:?",["GetProperty"]="m:any",["GetPropertyTransitions"]="m:?",["Priority"]="p:number",["Selector"]="p:string",["SelectorError"]="p:string",["SetDefaultPropertyTransition"]="m:nil",["SetProperties"]="m:nil",["SetProperty"]="m:nil",["SetPropertyTransition"]="m:nil",["SetPropertyTransitions"]="m:nil"}}
C.types["StyleSheet"]={parent="StyleBase",members={["GetDerives"]="m:?",["SetDerives"]="m:nil"}}
C.types["StylingService"]={parent="Instance",members={}}
C.types["SunRaysEffect"]={parent="PostEffect",members={["Intensity"]="p:number",["Spread"]="p:number"}}
C.types["SurfaceAppearance"]={parent="Instance",members={["AlphaMode"]="p:EnumAlphaMode",["Color"]="p:Color3",["ColorMapContent"]="p:Content",["EmissiveMaskContent"]="p:Content",["EmissiveStrength"]="p:number",["EmissiveTint"]="p:Color3",["MetalnessMapContent"]="p:Content",["NormalMapContent"]="p:Content",["ResampleMode"]="p:EnumResamplerMode",["RoughnessMapContent"]="p:Content",["SurfaceSlot"]="p:number"}}
C.types["SurfaceGui"]={parent="SurfaceGuiBase",members={["AlwaysOnTop"]="p:boolean",["Brightness"]="p:number",["CanvasSize"]="p:Vector2",["ClipsDescendants"]="p:boolean",["LightInfluence"]="p:number",["MaxDistance"]="p:number",["PixelsPerStud"]="p:number",["SizingMode"]="p:EnumSurfaceGuiSizingMode",["ToolPunchThroughDistance"]="p:number",["ZOffset"]="p:number"}}
C.types["SurfaceGuiBase"]={parent="LayerCollector",members={["Active"]="p:boolean",["Adornee"]="p:Instance",["Face"]="p:EnumNormalId"}}
C.types["SurfaceLight"]={parent="Light",members={["Angle"]="p:number",["Face"]="p:EnumNormalId",["Range"]="p:number"}}
C.types["SurfaceSelection"]={parent="PartAdornment",members={["TargetSurface"]="p:EnumNormalId"}}
C.types["SwimController"]={parent="ControllerBase",members={["AccelerationTime"]="p:number",["PitchMaxTorque"]="p:number",["PitchSpeedFactor"]="p:number",["RollMaxTorque"]="p:number",["RollSpeedFactor"]="p:number"}}
C.types["SyncScriptBuilder"]={parent="ScriptBuilder",members={["CompileTarget"]="p:EnumCompileTarget",["CoverageInfo"]="p:boolean",["DebugInfo"]="p:boolean",["PackAsSource"]="p:boolean"}}
C.types["SystemThemeService"]={parent="Instance",members={}}
C.types["TaskScheduler"]={parent="Instance",members={["SchedulerDutyCycle"]="p:number",["SchedulerRate"]="p:number",["ThreadPoolConfig"]="p:EnumThreadPoolConfig",["ThreadPoolSize"]="p:number"}}
C.types["Team"]={parent="Instance",members={["AutoAssignable"]="p:boolean",["GetPlayers"]="m:?",["PlayerAdded"]="e:RBXScriptSignal",["PlayerRemoved"]="e:RBXScriptSignal",["TeamColor"]="p:BrickColor"}}
C.types["TeamCreateData"]={parent="Instance",members={}}
C.types["TeamCreatePublishService"]={parent="Instance",members={}}
C.types["TeamCreateService"]={parent="Instance",members={}}
C.types["Teams"]={parent="Instance",members={["GetTeams"]="m:?",["RebalanceTeams"]="m:nil"}}
C.types["TelemetryService"]={parent="Instance",members={}}
C.types["TeleportAsyncResult"]={parent="Instance",members={["PrivateServerId"]="p:string",["ReservedServerAccessCode"]="p:string"}}
C.types["TeleportOptions"]={parent="Instance",members={["ForcePublicServer"]="p:boolean",["GetTeleportData"]="m:TeleportData",["ReservedServerId"]="p:string",["ServerInstanceId"]="p:string",["SetTeleportData"]="m:?",["VipServerId"]="p:string"}}
C.types["TeleportService"]={parent="Instance",members={["GetArrivingTeleportGui"]="m:ScreenGui",["GetLocalPlayerTeleportData"]="m:TeleportData",["GetPlayerPlaceInstanceAsync"]="m:?",["GetTeleportSetting"]="m:any",["LocalPlayerArrivedFromTeleport"]="e:RBXScriptSignal",["PromptExperienceDetailsAsync"]="m:EnumPromptExperienceDetailsResult",["ReserveServer"]="m:?",["ReserveServerAsync"]="m:?",["SetTeleportGui"]="m:nil",["SetTeleportSetting"]="m:nil",["Teleport"]="m:?",["TeleportAsync"]="m:TeleportAsyncResult",["TeleportInitFailed"]="e:RBXScriptSignal",["TeleportPartyAsync"]="m:string",["TeleportToPlaceInstance"]="m:?",["TeleportToPrivateServer"]="m:nil",["TeleportToSpawnByName"]="m:?"}}
C.types["TemporaryCageMeshProvider"]={parent="Instance",members={}}
C.types["TemporaryScriptService"]={parent="Instance",members={}}
C.types["Terrain"]={parent="BasePart",members={["AutowedgeCell"]="m:boolean",["AutowedgeCells"]="m:nil",["CellCenterToWorld"]="m:Vector3",["CellCornerToWorld"]="m:Vector3",["Clear"]="m:nil",["ClearVoxelsAsync_beta"]="m:nil",["CopyRegion"]="m:TerrainRegion",["CountCells"]="m:number",["Decoration"]="p:boolean",["FillBall"]="m:nil",["FillBlock"]="m:nil",["FillCylinder"]="m:nil",["FillRegion"]="m:nil",["FillWedge"]="m:nil",["GetCell"]="m:?",["GetMaterialColor"]="m:Color3",["GetMaterialSlot"]="m:?",["GetWaterCell"]="m:?",["GrassLength"]="p:number",["IterateVoxelsAsync_beta"]="m:TerrainIterateOperation",["MaxExtents"]="p:Region3int16",["ModifyVoxelsAsync_beta"]="m:TerrainModifyOperation",["PasteRegion"]="m:nil",["ReadVoxelChannels"]="m:?",["ReadVoxels"]="m:?",["ReadVoxelsAsync_beta"]="m:TerrainReadOperation",["ReplaceMaterial"]="m:nil",["ResetMaterialSlot"]="m:nil",["SetCell"]="m:nil",["SetCells"]="m:nil",["SetMaterialColor"]="m:nil",["SetMaterialSlot"]="m:nil",["SetWaterCell"]="m:nil",["WaterColor"]="p:Color3",["WaterReflectance"]="p:number",["WaterTransparency"]="p:number",["WaterWaveSize"]="p:number",["WaterWaveSpeed"]="p:number",["WorldToCell"]="m:Vector3",["WorldToCellPreferEmpty"]="m:Vector3",["WorldToCellPreferSolid"]="m:Vector3",["WriteVoxelChannels"]="m:nil",["WriteVoxels"]="m:nil",["WriteVoxelsAsync_beta"]="m:TerrainWriteOperation"}}
C.types["TerrainDetail"]={parent="Instance",members={["EmissiveStrength"]="p:number",["EmissiveTint"]="p:Color3",["Face"]="p:EnumTerrainFace",["MaterialPattern"]="p:EnumMaterialPattern",["StudsPerTile"]="p:number"}}
C.types["TerrainIterateOperation"]={parent="Object",members={["CommitBlock"]="m:RBXScriptSignal",["Ready"]="e:RBXScriptSignal"}}
C.types["TerrainModifyOperation"]={parent="Object",members={["CommitBlock"]="m:RBXScriptSignal",["Ready"]="e:RBXScriptSignal"}}
C.types["TerrainReadOperation"]={parent="Object",members={["Ready"]="e:RBXScriptSignal"}}
C.types["TerrainRegion"]={parent="Instance",members={["SizeInCells"]="p:Vector3"}}
C.types["TerrainWriteOperation"]={parent="Object",members={["CommitBlock"]="m:RBXScriptSignal",["GetBlock"]="m:?"}}
C.types["TestCase"]={parent="Object",members={["Assert"]="m:nil",["AssertLegacy"]="m:nil",["Check"]="m:nil",["EndTest"]="m:nil",["GetTestTags"]="m:?",["Message"]="m:nil",["Require"]="m:nil",["RequireLegacy"]="m:nil",["SuiteName"]="p:string",["TestId"]="p:string",["TestName"]="p:string",["TimeoutSec"]="p:number"}}
C.types["TestCoordinatorService"]={parent="Instance",members={["AwaitAllAsync"]="m:?",["AwaitAnyAsync"]="m:?",["AwaitSignalAsync"]="m:?",["BarrierAsync"]="m:nil",["Participant"]="m:ParticipantHandle",["Signal"]="m:nil"}}
C.types["TestExecutionContext"]={parent="Object",members={["Skip"]="m:nil"}}
C.types["TestFailure"]={parent="Object",members={["GetActual"]="m:any",["GetExpected"]="m:any",["GetSource"]="m:Instance",["Line"]="p:number",["Matcher"]="p:string",["Message"]="p:string",["StackTrace"]="p:string"}}
C.types["TestResult"]={parent="Object",members={["Duration"]="p:number",["FailedChecks"]="p:number",["GetFailures"]="m:?",["GetTestTags"]="m:?",["PassedChecks"]="p:number",["SkipReason"]="p:string",["Status"]="p:EnumTestCaseStatus",["SuiteName"]="p:string",["TestId"]="p:string",["TestName"]="p:string",["UncaughtError"]="p:string"}}
C.types["TestRunResult"]={parent="Object",members={["Duration"]="p:number",["Failed"]="p:number",["GetTests"]="m:?",["Passed"]="p:number",["Skipped"]="p:number",["Status"]="p:EnumTestRunStatus",["Summary"]="p:string",["Total"]="p:number"}}
C.types["TestService"]={parent="Instance",members={["AutoRuns"]="p:boolean",["CaptureScreenshotAsync"]="m:?",["Check"]="m:nil",["Checkpoint"]="m:nil",["Description"]="p:string",["Done"]="m:nil",["Enabled"]="p:boolean",["Error"]="m:nil",["ErrorCount"]="p:number",["ExecuteWithStudioRun"]="p:boolean",["Fail"]="m:nil",["FetchTestControlsAsync"]="m:?",["GetTestControlSchema"]="m:?",["GetTestControls"]="m:?",["IsPhysicsEnvironmentalThrottled"]="p:boolean",["IsSleepAllowed"]="p:boolean",["ListTests"]="m:?",["Message"]="m:nil",["NumberOfPlayers"]="p:number",["RegisterSuite"]="m:TestSuite",["RegisterTest"]="m:TestCase",["RegisterTestLegacy"]="m:TestCase",["RequestValidationAsync"]="m:?",["Require"]="m:nil",["ResetTestControl"]="m:nil",["ResetTestRegistry"]="m:nil",["RunTestsAsync"]="m:TestRunResult",["ScopeTime"]="m:?",["ServerCollectConditionalResult"]="e:RBXScriptSignal",["ServerCollectResult"]="e:RBXScriptSignal",["SetTestControl"]="m:nil",["SignalProfilingCapture"]="m:nil",["SignalProfilingStart"]="m:nil",["SignalProfilingStop"]="m:nil",["SimulateSecondsLag"]="p:number",["StartAudioCaptureAsync"]="m:?",["StartTestSession"]="m:nil",["StartVideoCaptureAsync"]="m:?",["StopAudioCaptureAsync"]="m:?",["StopTestSession"]="m:nil",["StopVideoCaptureAsync"]="m:?",["TakeSnapshot"]="m:nil",["TestCount"]="p:number",["TestRegistryChanged"]="e:RBXScriptSignal",["ThrottlePhysicsToRealtime"]="p:boolean",["Timeout"]="p:number",["Warn"]="m:nil",["WarnCount"]="p:number",["getTestSessionProviderStats"]="m:?",["isFeatureEnabled"]="m:boolean"}}
C.types["TestSuite"]={parent="Object",members={["GetTestTags"]="m:?",["RegisterTest"]="m:TestCase",["SuiteName"]="p:string",["TimeoutSec"]="p:number"}}
C.types["TextBox"]={parent="GuiObject",members={["CaptureFocus"]="m:nil",["ClearTextOnFocus"]="p:boolean",["ContentText"]="p:string",["CursorPosition"]="p:number",["FocusLost"]="e:RBXScriptSignal",["Focused"]="e:RBXScriptSignal",["Font"]="p:EnumFont",["FontFace"]="p:Font",["IsFocused"]="m:boolean",["LineHeight"]="p:number",["MaxVisibleGraphemes"]="p:number",["MultiLine"]="p:boolean",["OpenTypeFeatures"]="p:string",["OpenTypeFeaturesError"]="p:string",["PlaceholderColor3"]="p:Color3",["PlaceholderText"]="p:string",["ReleaseFocus"]="m:nil",["ReturnPressedFromOnScreenKeyboard"]="e:RBXScriptSignal",["RichText"]="p:boolean",["SelectionStart"]="p:number",["ShowNativeInput"]="p:boolean",["Text"]="p:string",["TextBounds"]="p:Vector2",["TextColor3"]="p:Color3",["TextDirection"]="p:EnumTextDirection",["TextEditable"]="p:boolean",["TextFits"]="p:boolean",["TextScaled"]="p:boolean",["TextSize"]="p:number",["TextStrokeColor3"]="p:Color3",["TextStrokeTransparency"]="p:number",["TextTransparency"]="p:number",["TextTruncate"]="p:EnumTextTruncate",["TextWrapped"]="p:boolean",["TextXAlignment"]="p:EnumTextXAlignment",["TextYAlignment"]="p:EnumTextYAlignment"}}
C.types["TextBoxService"]={parent="Instance",members={}}
C.types["TextButton"]={parent="GuiButton",members={["ContentText"]="p:string",["Font"]="p:EnumFont",["FontFace"]="p:Font",["LineHeight"]="p:number",["LocalizedText"]="p:string",["MaxVisibleGraphemes"]="p:number",["OpenTypeFeatures"]="p:string",["OpenTypeFeaturesError"]="p:string",["RichText"]="p:boolean",["Text"]="p:string",["TextBounds"]="p:Vector2",["TextColor3"]="p:Color3",["TextDirection"]="p:EnumTextDirection",["TextFits"]="p:boolean",["TextScaled"]="p:boolean",["TextSize"]="p:number",["TextStrokeColor3"]="p:Color3",["TextStrokeTransparency"]="p:number",["TextTransparency"]="p:number",["TextTruncate"]="p:EnumTextTruncate",["TextWrapped"]="p:boolean",["TextXAlignment"]="p:EnumTextXAlignment",["TextYAlignment"]="p:EnumTextYAlignment"}}
C.types["TextChannel"]={parent="Instance",members={["AddPlayersOnJoin"]="p:boolean",["AddUserAsync"]="m:?",["DirectChatRequester"]="p:Player",["DisplaySystemMessage"]="m:TextChatMessage",["MessageReceived"]="e:RBXScriptSignal",["OnIncomingMessage"]="p:?",["SendAsync"]="m:TextChatMessage",["SetDirectChatRequester"]="m:nil",["ShouldDeliverCallback"]="p:?"}}
C.types["TextChannelWindow"]={parent="GuiObject",members={["FontFace"]="p:Font",["ShowAvatars"]="p:boolean",["Target"]="p:TextChannel",["UseDefaultFont"]="p:boolean"}}
C.types["TextChatCommand"]={parent="Instance",members={["AutocompleteVisible"]="p:boolean",["DeliverMessage"]="p:boolean",["Enabled"]="p:boolean",["MatchMode"]="p:EnumTextChatCommandMatchMode",["PrimaryAlias"]="p:string",["SecondaryAlias"]="p:string",["Triggered"]="e:RBXScriptSignal"}}
C.types["TextChatConfigurations"]={parent="Instance",members={}}
C.types["TextChatMessage"]={parent="Instance",members={["BubbleChatMessageProperties"]="p:BubbleChatMessageProperties",["ChatWindowMessageProperties"]="p:ChatWindowMessageProperties",["MessageId"]="p:string",["Metadata"]="p:string",["PrefixText"]="p:string",["Status"]="p:EnumTextChatMessageStatus",["Text"]="p:string",["TextChannel"]="p:TextChannel",["TextSource"]="p:TextSource",["Timestamp"]="p:DateTime",["Translation"]="p:string"}}
C.types["TextChatMessageProperties"]={parent="Instance",members={["PrefixText"]="p:string",["Text"]="p:string",["Translation"]="p:string"}}
C.types["TextChatService"]={parent="Instance",members={["BubbleChatConfiguration"]="p:BubbleChatConfiguration",["BubbleDisplayed"]="e:RBXScriptSignal",["CanUserChatAsync"]="m:boolean",["CanUsersChatAsync"]="m:boolean",["CanUsersDirectChatAsync"]="m:?",["ChannelTabsConfiguration"]="p:ChannelTabsConfiguration",["ChatInputBarConfiguration"]="p:ChatInputBarConfiguration",["ChatTranslationEnabled"]="p:boolean",["ChatVersion"]="p:EnumChatVersion",["ChatWindowConfiguration"]="p:ChatWindowConfiguration",["CreateDefaultCommands"]="p:boolean",["CreateDefaultTextChannels"]="p:boolean",["DisplayBubble"]="m:nil",["GetChatGroupsAsync"]="m:?",["MessageReceived"]="e:RBXScriptSignal",["OnBubbleAdded"]="p:?",["OnChatWindowAdded"]="p:?",["OnIncomingMessage"]="p:?",["SendingMessage"]="e:RBXScriptSignal"}}
C.types["TextDocument"]={parent="Instance",members={["ReadAsync"]="m:string",["TextContent"]="p:Content"}}
C.types["TextFilterResult"]={parent="Instance",members={["GetChatForUserAsync"]="m:string",["GetNonChatStringForBroadcastAsync"]="m:string",["GetNonChatStringForUserAsync"]="m:string"}}
C.types["TextFilterTranslatedResult"]={parent="Instance",members={["GetTranslationForLocale"]="m:TextFilterResult",["GetTranslations"]="m:?",["SourceLanguage"]="p:string",["SourceText"]="p:TextFilterResult"}}
C.types["TextGenerator"]={parent="Instance",members={["GenerateTextAsync"]="m:?",["Seed"]="p:number",["SystemPrompt"]="p:string",["Temperature"]="p:number",["TopP"]="p:number"}}
C.types["TextLabel"]={parent="GuiLabel",members={["ContentText"]="p:string",["Font"]="p:EnumFont",["FontFace"]="p:Font",["LineHeight"]="p:number",["LocalizedText"]="p:string",["MaxVisibleGraphemes"]="p:number",["OpenTypeFeatures"]="p:string",["OpenTypeFeaturesError"]="p:string",["RichText"]="p:boolean",["Text"]="p:string",["TextBounds"]="p:Vector2",["TextColor3"]="p:Color3",["TextDirection"]="p:EnumTextDirection",["TextFits"]="p:boolean",["TextScaled"]="p:boolean",["TextSize"]="p:number",["TextStrokeColor3"]="p:Color3",["TextStrokeTransparency"]="p:number",["TextTransparency"]="p:number",["TextTruncate"]="p:EnumTextTruncate",["TextWrapped"]="p:boolean",["TextXAlignment"]="p:EnumTextXAlignment",["TextYAlignment"]="p:EnumTextYAlignment"}}
C.types["TextService"]={parent="Instance",members={["FilterAndTranslateStringAsync"]="m:TextFilterTranslatedResult",["FilterStringAsync"]="m:TextFilterResult",["GetFamilyInfoAsync"]="m:?",["GetTextBoundsAsync"]="m:Vector2",["GetTextSize"]="m:Vector2",["GetTextSizeOffsetAsync"]="m:number"}}
C.types["TextSource"]={parent="Instance",members={["CanSend"]="p:boolean",["UserId"]="p:number"}}
C.types["Texture"]={parent="Decal",members={["OffsetStudsU"]="p:number",["OffsetStudsV"]="p:number",["StudsPerTileU"]="p:number",["StudsPerTileV"]="p:number"}}
C.types["TextureGenerationPartGroup"]={parent="Instance",members={}}
C.types["TextureGenerationService"]={parent="Instance",members={}}
C.types["TextureGenerationUnwrappingRequest"]={parent="Instance",members={}}
C.types["ThirdPartyUserService"]={parent="Instance",members={}}
C.types["ThreadState"]={parent="Instance",members={}}
C.types["TimerService"]={parent="Instance",members={}}
C.types["ToastNotificationService"]={parent="Instance",members={}}
C.types["Tool"]={parent="BackpackItem",members={["Activate"]="m:nil",["Activated"]="e:RBXScriptSignal",["CanBeDropped"]="p:boolean",["Deactivate"]="m:nil",["Deactivated"]="e:RBXScriptSignal",["Enabled"]="p:boolean",["Equipped"]="e:RBXScriptSignal",["Grip"]="p:CFrame",["GripForward"]="p:Vector3",["GripPos"]="p:Vector3",["GripRight"]="p:Vector3",["GripUp"]="p:Vector3",["ManualActivationOnly"]="p:boolean",["RequiresHandle"]="p:boolean",["ToolTip"]="p:string",["Unequipped"]="e:RBXScriptSignal"}}
C.types["Torque"]={parent="Constraint",members={["RelativeTo"]="p:EnumActuatorRelativeTo",["Torque"]="p:Vector3"}}
C.types["TorsionSpringConstraint"]={parent="Constraint",members={["Coils"]="p:number",["CurrentAngle"]="p:number",["Damping"]="p:number",["LimitsEnabled"]="p:boolean",["MaxAngle"]="p:number",["MaxTorque"]="p:number",["Radius"]="p:number",["Restitution"]="p:number",["Stiffness"]="p:number"}}
C.types["TotalCountTimeIntervalItem"]={parent="StatsItem",members={}}
C.types["TouchInputService"]={parent="Instance",members={}}
C.types["TouchTransmitter"]={parent="Instance",members={}}
C.types["TraceRouteService"]={parent="Instance",members={}}
C.types["TracerService"]={parent="Instance",members={}}
C.types["TrackerLodController"]={parent="Instance",members={["AudioMode"]="p:EnumTrackerLodFlagMode",["VideoExtrapolationMode"]="p:EnumTrackerExtrapolationFlagMode",["VideoLodMode"]="p:EnumTrackerLodValueMode",["VideoMode"]="p:EnumTrackerLodFlagMode"}}
C.types["TrackerStreamAnimation"]={parent="Instance",members={}}
C.types["Trail"]={parent="Instance",members={["Attachment0"]="p:Attachment",["Attachment1"]="p:Attachment",["Brightness"]="p:number",["Clear"]="m:nil",["Color"]="p:ColorSequence",["Enabled"]="p:boolean",["FaceCamera"]="p:boolean",["Lifetime"]="p:number",["LightEmission"]="p:number",["LightInfluence"]="p:number",["LocalTransparencyModifier"]="p:number",["MaxLength"]="p:number",["MinLength"]="p:number",["OnClearRequested"]="e:RBXScriptSignal",["Texture"]="p:ContentId",["TextureContent"]="p:Content",["TextureLength"]="p:number",["TextureMode"]="p:EnumTextureMode",["Transparency"]="p:NumberSequence",["WidthScale"]="p:NumberSequence"}}
C.types["Translator"]={parent="Instance",members={["FormatByKey"]="m:string",["LocaleId"]="p:string",["Translate"]="m:string"}}
C.types["TremoloSoundEffect"]={parent="SoundEffect",members={["Depth"]="p:number",["Duty"]="p:number",["Frequency"]="p:number"}}
C.types["TriangleMeshPart"]={parent="BasePart",members={["CollisionFidelity"]="p:EnumCollisionFidelity",["CollisionPrecision"]="p:number",["FluidFidelity"]="p:EnumFluidFidelity",["MeshSize"]="p:Vector3"}}
C.types["TrussPart"]={parent="BasePart",members={["Style"]="p:EnumStyle"}}
C.types["TutorialService"]={parent="Instance",members={}}
C.types["Tween"]={parent="TweenBase",members={["Instance"]="p:Instance",["TweenInfo"]="p:TweenInfo"}}
C.types["TweenBase"]={parent="Instance",members={["Cancel"]="m:nil",["Completed"]="e:RBXScriptSignal",["Pause"]="m:nil",["Play"]="m:nil",["PlaybackState"]="p:EnumPlaybackState"}}
C.types["TweenInfo"]={parent=nil,members={["DelayTime"]="p:number",["EasingDirection"]="p:EnumEasingDirection",["EasingStyle"]="p:EnumEasingStyle",["RepeatCount"]="p:number",["Reverses"]="p:boolean",["Time"]="p:number"}}
C.types["TweenService"]={parent="Instance",members={["Create"]="m:Tween",["GetValue"]="m:number",["SmoothDamp"]="m:?"}}
C.types["UDim"]={parent=nil,members={["Offset"]="p:number",["Scale"]="p:number"}}
C.types["UDim2"]={parent=nil,members={["Height"]="p:UDim",["Lerp"]="m:UDim2",["Width"]="p:UDim",["X"]="p:UDim",["Y"]="p:UDim"}}
C.types["UGCAvatarService"]={parent="Instance",members={}}
C.types["UGCValidationService"]={parent="Instance",members={}}
C.types["UIAspectRatioConstraint"]={parent="UIConstraint",members={["AspectRatio"]="p:number",["AspectType"]="p:EnumAspectType",["DominantAxis"]="p:EnumDominantAxis"}}
C.types["UIBase"]={parent="Instance",members={}}
C.types["UIBlur"]={parent="UIComponent",members={["Color"]="p:Color3",["Enabled"]="p:boolean",["Strength"]="p:EnumUIBlurStrength",["Transparency"]="p:number"}}
C.types["UIComponent"]={parent="UIBase",members={}}
C.types["UIConstraint"]={parent="UIComponent",members={}}
C.types["UICorner"]={parent="UIComponent",members={["BottomLeftRadius"]="p:UDim",["BottomRightRadius"]="p:UDim",["CornerRadius"]="p:UDim",["TopLeftRadius"]="p:UDim",["TopRightRadius"]="p:UDim"}}
C.types["UIDragDetector"]={parent="UIComponent",members={["ActivatedCursorIcon"]="p:ContentId",["ActivatedCursorIconContent"]="p:Content",["AddConstraintFunction"]="m:RBXScriptConnection",["BoundingBehavior"]="p:EnumUIDragDetectorBoundingBehavior",["BoundingUI"]="p:GuiBase2d",["CursorIcon"]="p:ContentId",["CursorIconContent"]="p:Content",["DragAxis"]="p:Vector2",["DragContinue"]="e:RBXScriptSignal",["DragEnd"]="e:RBXScriptSignal",["DragRelativity"]="p:EnumUIDragDetectorDragRelativity",["DragRotation"]="p:number",["DragSpace"]="p:EnumUIDragDetectorDragSpace",["DragStart"]="e:RBXScriptSignal",["DragStyle"]="p:EnumUIDragDetectorDragStyle",["DragUDim2"]="p:UDim2",["Enabled"]="p:boolean",["GetReferencePosition"]="m:UDim2",["GetReferenceRotation"]="m:number",["MaxDragAngle"]="p:number",["MaxDragTranslation"]="p:UDim2",["MinDragAngle"]="p:number",["MinDragTranslation"]="p:UDim2",["ReferenceUIInstance"]="p:GuiObject",["ResponseStyle"]="p:EnumUIDragDetectorResponseStyle",["Selectable"]="p:boolean",["SelectionModeDragSpeed"]="p:UDim2",["SelectionModeRotateSpeed"]="p:number",["SetDragStyleFunction"]="m:nil",["UIDragSpeedAxisMapping"]="p:EnumUIDragSpeedAxisMapping"}}
C.types["UIDragDetectorService"]={parent="Instance",members={}}
C.types["UIFlexItem"]={parent="UIComponent",members={["FlexMode"]="p:EnumUIFlexMode",["GrowRatio"]="p:number",["ItemLineAlignment"]="p:EnumItemLineAlignment",["ShrinkRatio"]="p:number"}}
C.types["UIGradient"]={parent="UIComponent",members={["Color"]="p:ColorSequence",["Enabled"]="p:boolean",["Offset"]="p:Vector2",["Rotation"]="p:number",["Scale"]="p:number",["TileMode"]="p:EnumGradientTileMode",["Transparency"]="p:NumberSequence",["Type"]="p:EnumGradientType"}}
C.types["UIGridLayout"]={parent="UIGridStyleLayout",members={["AbsoluteCellCount"]="p:Vector2",["AbsoluteCellSize"]="p:Vector2",["CellPadding"]="p:UDim2",["CellSize"]="p:UDim2",["FillDirectionMaxCells"]="p:number",["StartCorner"]="p:EnumStartCorner"}}
C.types["UIGridStyleLayout"]={parent="UILayout",members={["AbsoluteContentSize"]="p:Vector2",["ApplyLayout"]="m:nil",["FillDirection"]="p:EnumFillDirection",["HorizontalAlignment"]="p:EnumHorizontalAlignment",["SetCustomSortFunction"]="m:nil",["SortOrder"]="p:EnumSortOrder",["VerticalAlignment"]="p:EnumVerticalAlignment"}}
C.types["UILayout"]={parent="UIComponent",members={}}
C.types["UIListLayout"]={parent="UIGridStyleLayout",members={["HorizontalFlex"]="p:EnumUIFlexAlignment",["ItemLineAlignment"]="p:EnumItemLineAlignment",["Padding"]="p:UDim",["VerticalFlex"]="p:EnumUIFlexAlignment",["Wraps"]="p:boolean"}}
C.types["UIPadding"]={parent="UIComponent",members={["PaddingBottom"]="p:UDim",["PaddingLeft"]="p:UDim",["PaddingRight"]="p:UDim",["PaddingTop"]="p:UDim"}}
C.types["UIPageLayout"]={parent="UIGridStyleLayout",members={["Animated"]="p:boolean",["Circular"]="p:boolean",["CurrentPage"]="p:GuiObject",["EasingDirection"]="p:EnumEasingDirection",["EasingStyle"]="p:EnumEasingStyle",["GamepadInputEnabled"]="p:boolean",["JumpTo"]="m:nil",["JumpToIndex"]="m:nil",["Next"]="m:nil",["Padding"]="p:UDim",["PageEnter"]="e:RBXScriptSignal",["PageLeave"]="e:RBXScriptSignal",["Previous"]="m:nil",["ScrollWheelInputEnabled"]="p:boolean",["Stopped"]="e:RBXScriptSignal",["TouchInputEnabled"]="p:boolean",["TweenTime"]="p:number"}}
C.types["UIScale"]={parent="UIComponent",members={["Scale"]="p:number"}}
C.types["UIShadow"]={parent="UIComponent",members={["BlurRadius"]="p:UDim",["Color"]="p:Color3",["Enabled"]="p:boolean",["Inset"]="p:boolean",["Mode"]="p:EnumApplyShadowMode",["Offset"]="p:UDim2",["ShowBehindParent"]="p:boolean",["Spread"]="p:UDim2",["Transparency"]="p:number",["ZIndex"]="p:number"}}
C.types["UISizeConstraint"]={parent="UIConstraint",members={["MaxSize"]="p:Vector2",["MinSize"]="p:Vector2"}}
C.types["UIStroke"]={parent="UIComponent",members={["ApplyStrokeMode"]="p:EnumApplyStrokeMode",["BorderOffset"]="p:UDim",["BorderStrokePosition"]="p:EnumBorderStrokePosition",["Color"]="p:Color3",["Enabled"]="p:boolean",["LineJoinMode"]="p:EnumLineJoinMode",["StrokeSizingMode"]="p:EnumStrokeSizingMode",["Thickness"]="p:number",["Transparency"]="p:number",["ZIndex"]="p:number"}}
C.types["UITableLayout"]={parent="UIGridStyleLayout",members={["FillEmptySpaceColumns"]="p:boolean",["FillEmptySpaceRows"]="p:boolean",["MajorAxis"]="p:EnumTableMajorAxis",["Padding"]="p:UDim2"}}
C.types["UITextSizeConstraint"]={parent="UIConstraint",members={["MaxTextSize"]="p:number",["MinTextSize"]="p:number"}}
C.types["UnionOperation"]={parent="PartOperation",members={}}
C.types["UniqueIdLookupService"]={parent="Instance",members={["GetOrCreateUniqueIdRemoteCommand"]="m:string"}}
C.types["UniversalConstraint"]={parent="Constraint",members={["LimitsEnabled"]="p:boolean",["MaxAngle"]="p:number",["Radius"]="p:number",["Restitution"]="p:number"}}
C.types["UnreliableRemoteEvent"]={parent="BaseRemoteEvent",members={["FireAllClients"]="m:?",["FireClient"]="m:?",["FireServer"]="m:?",["OnClientEvent"]="e:RBXScriptSignal",["OnServerEvent"]="e:RBXScriptSignal"}}
C.types["UnvalidatedAssetService"]={parent="Instance",members={}}
C.types["User"]={parent=nil,members={["DomainId"]="p:number",["DomainType"]="p:EnumDomainType",["Id"]="p:number",["ToString"]="m:string"}}
C.types["UserGameSettings"]={parent="Instance",members={["ComputerCameraMovementMode"]="p:EnumComputerCameraMovementMode",["ComputerMovementMode"]="p:EnumComputerMovementMode",["ControlMode"]="p:EnumControlMode",["FullscreenChanged"]="e:RBXScriptSignal",["GamepadCameraSensitivity"]="p:number",["GetCameraYInvertValue"]="m:number",["GetOnboardingCompleted"]="m:boolean",["InFullScreen"]="m:boolean",["InStudioMode"]="m:boolean",["MouseSensitivity"]="p:number",["RCCProfilerRecordFrameRate"]="p:number",["RCCProfilerRecordTimeFrame"]="p:number",["RotationType"]="p:EnumRotationType",["SavedQualityLevel"]="p:EnumSavedQualitySetting",["SetCameraYInvertVisible"]="m:nil",["SetGamepadCameraSensitivityVisible"]="m:nil",["SetOnboardingCompleted"]="m:nil",["StudioModeChanged"]="e:RBXScriptSignal",["TouchCameraMovementMode"]="p:EnumTouchCameraMovementMode",["TouchMovementMode"]="p:EnumTouchMovementMode",["VRSmoothRotationEnabled"]="p:boolean",["VignetteEnabled"]="p:boolean"}}
C.types["UserInputService"]={parent="Instance",members={["AccelerometerEnabled"]="p:boolean",["CreateVirtualInput"]="m:Object",["DeviceAccelerationChanged"]="e:RBXScriptSignal",["DeviceGravityChanged"]="e:RBXScriptSignal",["DeviceRotationChanged"]="e:RBXScriptSignal",["GamepadConnected"]="e:RBXScriptSignal",["GamepadDisconnected"]="e:RBXScriptSignal",["GamepadEnabled"]="p:boolean",["GamepadSupports"]="m:boolean",["GetConnectedGamepads"]="m:?",["GetDeviceAcceleration"]="m:InputObject",["GetDeviceGravity"]="m:InputObject",["GetDeviceRotation"]="m:?",["GetFocusedTextBox"]="m:TextBox",["GetGamepadConnected"]="m:boolean",["GetGamepadState"]="m:?",["GetImageForKeyCode"]="m:ContentId",["GetKeysPressed"]="m:?",["GetLastInputType"]="m:EnumUserInputType",["GetMouseButtonsPressed"]="m:?",["GetMouseDelta"]="m:Vector2",["GetMouseLocation"]="m:Vector2",["GetNavigationGamepads"]="m:?",["GetStringForKeyCode"]="m:string",["GetSupportedGamepadKeyCodes"]="m:?",["GetUserCFrame"]="m:CFrame",["GyroscopeEnabled"]="p:boolean",["InputBegan"]="e:RBXScriptSignal",["InputChanged"]="e:RBXScriptSignal",["InputEnded"]="e:RBXScriptSignal",["IsGamepadButtonDown"]="m:boolean",["IsKeyDown"]="m:boolean",["IsMouseButtonPressed"]="m:boolean",["IsNavigationGamepad"]="m:boolean",["JumpRequest"]="e:RBXScriptSignal",["KeyboardEnabled"]="p:boolean",["LastInputTypeChanged"]="e:RBXScriptSignal",["MouseBehavior"]="p:EnumMouseBehavior",["MouseDeltaSensitivity"]="p:number",["MouseEnabled"]="p:boolean",["MouseIcon"]="p:ContentId",["MouseIconContent"]="p:Content",["MouseIconEnabled"]="p:boolean",["OnScreenKeyboardPosition"]="p:Vector2",["OnScreenKeyboardSize"]="p:Vector2",["OnScreenKeyboardVisible"]="p:boolean",["PointerAction"]="e:RBXScriptSignal",["PreferredInput"]="p:EnumPreferredInput",["RecenterUserHeadCFrame"]="m:nil",["SetNavigationGamepad"]="m:nil",["TextBoxFocusReleased"]="e:RBXScriptSignal",["TextBoxFocused"]="e:RBXScriptSignal",["TouchDrag"]="e:RBXScriptSignal",["TouchEnabled"]="p:boolean",["TouchEnded"]="e:RBXScriptSignal",["TouchLongPress"]="e:RBXScriptSignal",["TouchMoved"]="e:RBXScriptSignal",["TouchPan"]="e:RBXScriptSignal",["TouchPinch"]="e:RBXScriptSignal",["TouchRotate"]="e:RBXScriptSignal",["TouchStarted"]="e:RBXScriptSignal",["TouchSwipe"]="e:RBXScriptSignal",["TouchTap"]="e:RBXScriptSignal",["TouchTapInWorld"]="e:RBXScriptSignal",["VREnabled"]="p:boolean",["WindowFocusReleased"]="e:RBXScriptSignal",["WindowFocused"]="e:RBXScriptSignal"}}
C.types["UserService"]={parent="Instance",members={["GetUserFromGlobalUserIdAsync"]="m:User",["GetUserInfosByUserIdsAsync"]="m:?"}}
C.types["UserSettings"]={parent="GenericSettings",members={["GameSettings"]="p:UserGameSettings",["GetService"]="m:UserGameSettings",["IsUserFeatureEnabled"]="m:boolean",["Reset"]="m:nil"}}
C.types["UserStorageService"]={parent="LocalStorageService",members={}}
C.types["VRService"]={parent="Instance",members={["AutomaticScaling"]="p:EnumVRScaling",["AvatarGestures"]="p:boolean",["ControllerModels"]="p:EnumVRControllerModelMode",["FadeOutViewOnCollision"]="p:boolean",["GetTouchpadMode"]="m:EnumVRTouchpadMode",["GetUserCFrame"]="m:CFrame",["GetUserCFrameEnabled"]="m:boolean",["GuiInputUserCFrame"]="p:EnumUserCFrame",["LaserPointer"]="p:EnumVRLaserPointerMode",["NavigationRequested"]="e:RBXScriptSignal",["RecenterUserHeadCFrame"]="m:nil",["RequestNavigation"]="m:nil",["SetTouchpadMode"]="m:nil",["ThirdPersonFollowCamEnabled"]="p:boolean",["TouchpadModeChanged"]="e:RBXScriptSignal",["UserCFrameChanged"]="e:RBXScriptSignal",["UserCFrameEnabled"]="e:RBXScriptSignal",["VREnabled"]="p:boolean"}}
C.types["VRStatusService"]={parent="Instance",members={}}
C.types["ValueBase"]={parent="Instance",members={}}
C.types["ValueCurve"]={parent="Instance",members={["GetKeyAtIndex"]="m:ValueCurveKey",["GetKeyIndicesAtTime"]="m:?",["GetKeys"]="m:?",["GetValueAtTime"]="m:any",["InsertKey"]="m:?",["InsertKeyValue"]="m:?",["Length"]="p:number",["RemoveKeyAtIndex"]="m:number",["SetKeys"]="m:number",["ValueType"]="p:string"}}
C.types["ValueCurveKey"]={parent=nil,members={["Interpolation"]="p:EnumKeyInterpolationMode",["LeftTangent"]="p:number",["RightTangent"]="p:number",["Time"]="p:number",["Value"]="p:any"}}
C.types["Vector2"]={parent=nil,members={["Abs"]="m:Vector2",["Angle"]="m:number",["Ceil"]="m:Vector2",["Cross"]="m:number",["Dot"]="m:number",["Floor"]="m:Vector2",["FuzzyEq"]="m:boolean",["Lerp"]="m:Vector2",["Magnitude"]="p:number",["Max"]="m:Vector2",["Min"]="m:Vector2",["Sign"]="m:Vector2",["Unit"]="p:Vector2",["X"]="p:number",["Y"]="p:number",["lerp"]="m:Vector2"}}
C.types["Vector2int16"]={parent=nil,members={["X"]="p:number",["Y"]="p:number"}}
C.types["Vector3"]={parent=nil,members={["Abs"]="m:Vector3",["Angle"]="m:number",["Ceil"]="m:Vector3",["Cross"]="m:Vector3",["Dot"]="m:number",["Floor"]="m:Vector3",["FuzzyEq"]="m:boolean",["Lerp"]="m:Vector3",["Magnitude"]="p:number",["Max"]="m:Vector3",["Min"]="m:Vector3",["Sign"]="m:Vector3",["Unit"]="p:Vector3",["X"]="p:number",["Y"]="p:number",["Z"]="p:number",["lerp"]="m:Vector3"}}
C.types["Vector3Curve"]={parent="Instance",members={["GetValueAtTime"]="m:?",["X"]="m:FloatCurve",["Y"]="m:FloatCurve",["Z"]="m:FloatCurve"}}
C.types["Vector3Value"]={parent="ValueBase",members={["Changed"]="e:RBXScriptSignal",["Value"]="p:Vector3"}}
C.types["Vector3int16"]={parent=nil,members={["X"]="p:number",["Y"]="p:number",["Z"]="p:number"}}
C.types["VectorForce"]={parent="Constraint",members={["ApplyAtCenterOfMass"]="p:boolean",["Force"]="p:Vector3",["RelativeTo"]="p:EnumActuatorRelativeTo"}}
C.types["VehicleController"]={parent="Controller",members={}}
C.types["VehicleSeat"]={parent="BasePart",members={["AreHingesDetected"]="p:number",["Disabled"]="p:boolean",["HeadsUpDisplay"]="p:boolean",["MaxSpeed"]="p:number",["Occupant"]="p:Humanoid",["RemoteCreateSeatWeld"]="e:RBXScriptSignal",["RemoteDestroySeatWeld"]="e:RBXScriptSignal",["Sit"]="m:nil",["Steer"]="p:number",["SteerFloat"]="p:number",["Throttle"]="p:number",["ThrottleFloat"]="p:number",["Torque"]="p:number",["TurnSpeed"]="p:number"}}
C.types["VelocityMotor"]={parent="JointInstance",members={["CurrentAngle"]="p:number",["DesiredAngle"]="p:number",["Hole"]="p:Hole",["MaxVelocity"]="p:number"}}
C.types["VersionControlService"]={parent="Instance",members={}}
C.types["VideoCapture"]={parent="Capture",members={["TimeLength"]="p:number"}}
C.types["VideoCaptureService"]={parent="Instance",members={["ClearMockInput"]="m:nil",["SetMockInputAsync"]="m:?"}}
C.types["VideoDeviceInput"]={parent="Instance",members={["Active"]="p:boolean",["CameraId"]="p:string",["CaptureQuality"]="p:EnumVideoDeviceCaptureQuality",["IsReady"]="p:boolean"}}
C.types["VideoDisplay"]={parent="GuiObject",members={["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["ResampleMode"]="p:EnumResamplerMode",["ScaleType"]="p:EnumScaleType",["TileSize"]="p:UDim2",["VideoColor3"]="p:Color3",["VideoRectOffset"]="p:Vector2",["VideoRectSize"]="p:Vector2",["VideoTransparency"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["VideoFrame"]={parent="GuiObject",members={["DidLoop"]="e:RBXScriptSignal",["Ended"]="e:RBXScriptSignal",["InternalVideoUsage"]="p:EnumInternalVideoUsage",["InternalVideoUsageLabel"]="p:string",["IsLoaded"]="p:boolean",["Loaded"]="e:RBXScriptSignal",["Looped"]="p:boolean",["MaximumResolution"]="p:EnumVideoSampleSize",["Pause"]="m:nil",["Paused"]="e:RBXScriptSignal",["Play"]="m:nil",["Played"]="e:RBXScriptSignal",["Playing"]="p:boolean",["Resolution"]="p:Vector2",["RollOffMaxDistance"]="p:number",["RollOffMinDistance"]="p:number",["RollOffMode"]="p:EnumRollOffMode",["SubtitlesChanged"]="e:RBXScriptSignal",["TimeLength"]="p:number",["TimePosition"]="p:number",["Video"]="p:ContentId",["VideoContent"]="p:Content",["Volume"]="p:number"}}
C.types["VideoPlayer"]={parent="Instance",members={["DidEnd"]="e:RBXScriptSignal",["DidLoop"]="e:RBXScriptSignal",["GetConnectedWires"]="m:?",["GetInputPins"]="m:?",["GetOutputPins"]="m:?",["InternalVideoUsage"]="p:EnumInternalVideoUsage",["InternalVideoUsageLabel"]="p:string",["IsLoaded"]="p:boolean",["IsPlaying"]="p:boolean",["LoadAsync"]="m:EnumAssetFetchStatus",["Looping"]="p:boolean",["MaximumResolution"]="p:EnumVideoSampleSize",["Pause"]="m:nil",["Play"]="m:nil",["PlayFailed"]="e:RBXScriptSignal",["PlaybackSpeed"]="p:number",["Resolution"]="p:Vector2",["TimeLength"]="p:number",["TimePosition"]="p:number",["Unload"]="m:nil",["VideoContent"]="p:Content",["Volume"]="p:number",["WiringChanged"]="e:RBXScriptSignal"}}
C.types["VideoSampler"]={parent="Object",members={["GetSamplesAtTimesAsync"]="m:?",["TimeLength"]="p:number",["VideoContent"]="p:Content"}}
C.types["VideoScreenCaptureService"]={parent="Instance",members={}}
C.types["VideoService"]={parent="Instance",members={["CreateVideoSamplerAsync"]="m:VideoSampler"}}
C.types["ViewportCamera"]={parent="Camera",members={}}
C.types["ViewportFrame"]={parent="GuiObject",members={["Ambient"]="p:Color3",["CurrentCamera"]="p:Camera",["ImageColor3"]="p:Color3",["ImageTransparency"]="p:number",["LightColor"]="p:Color3",["LightDirection"]="p:Vector3"}}
C.types["VirtualFileSystem"]={parent="Instance",members={}}
C.types["VirtualInput"]={parent="Object",members={["ScreenInsets"]="p:EnumScreenInsets",["SendKey"]="m:nil",["SendMouseButton"]="m:nil",["SendMouseDelta"]="m:nil",["SendMousePosition"]="m:nil",["SendPointerAction"]="m:nil",["SendTextInput"]="m:nil",["SendTouch"]="m:nil"}}
C.types["VirtualInputManager"]={parent="Instance",members={}}
C.types["VirtualUser"]={parent="Instance",members={}}
C.types["VisibilityCheckDispatcher"]={parent="Instance",members={}}
C.types["Visit"]={parent="Instance",members={}}
C.types["VisualizationMode"]={parent="Instance",members={}}
C.types["VisualizationModeCategory"]={parent="Instance",members={}}
C.types["VisualizationModeService"]={parent="Instance",members={}}
C.types["VoiceChatInternal"]={parent="Instance",members={["GetAudioProcessingSettings"]="m:?",["GetMicDevices"]="m:?",["GetParticipants"]="m:?",["GetVoiceChatApiVersion"]="m:number",["GetVoiceChatAvailable"]="m:number",["IsPublishPaused"]="m:boolean",["IsSubscribePaused"]="m:boolean",["IsVoiceEnabledForUserIdAsync"]="m:boolean",["JoinByGroupId"]="m:boolean",["JoinByGroupIdToken"]="m:boolean",["Leave"]="m:nil",["PublishPause"]="m:boolean",["SetMicDevice"]="m:nil",["SubscribePause"]="m:boolean",["SubscribePauseAll"]="m:boolean"}}
C.types["VoiceChatService"]={parent="Instance",members={["DefaultDistanceAttenuation"]="p:EnumVoiceChatDistanceAttenuationType",["EnableDefaultVoice"]="p:boolean",["GetChatGroupsAsync"]="m:?",["IsVoiceEnabledForUserIdAsync"]="m:boolean",["UseAudioApi"]="p:EnumAudioApiRollout"}}
C.types["VoxelBuffer"]={parent="Object",members={}}
C.types["WebSocketClient"]={parent="Instance",members={["Close"]="m:nil",["Closed"]="e:RBXScriptSignal",["ConnectionState"]="p:EnumWebSocketState",["MessageReceived"]="e:RBXScriptSignal",["Opened"]="e:RBXScriptSignal",["Send"]="m:nil"}}
C.types["WebSocketService"]={parent="Instance",members={["CreateClient"]="m:WebSocketClient"}}
C.types["WebStreamClient"]={parent="Object",members={["Close"]="m:nil",["Closed"]="e:RBXScriptSignal",["ConnectionState"]="p:EnumWebStreamClientState",["Error"]="e:RBXScriptSignal",["MessageReceived"]="e:RBXScriptSignal",["Opened"]="e:RBXScriptSignal",["Send"]="m:nil"}}
C.types["WebViewService"]={parent="Instance",members={}}
C.types["WedgePart"]={parent="FormFactorPart",members={}}
C.types["Weld"]={parent="JointInstance",members={}}
C.types["WeldConstraint"]={parent="Instance",members={["Active"]="p:boolean",["Enabled"]="p:boolean",["Part0"]="p:BasePart",["Part1"]="p:BasePart"}}
C.types["WindowProtocolService"]={parent="Instance",members={}}
C.types["Wire"]={parent="Instance",members={["Connected"]="p:boolean",["SourceInstance"]="p:Instance",["SourceName"]="p:string",["TargetInstance"]="p:Instance",["TargetName"]="p:string"}}
C.types["WireframeHandleAdornment"]={parent="HandleAdornment",members={["AddLine"]="m:nil",["AddLines"]="m:nil",["AddPath"]="m:nil",["AddText"]="m:nil",["Clear"]="m:nil",["Scale"]="p:Vector3",["Thickness"]="p:number"}}
C.types["Workspace"]={parent="WorldRoot",members={["AirDensity"]="p:number",["AirTurbulenceIntensity"]="p:number",["AllowThirdPartySales"]="p:boolean",["AuthorityMode"]="p:EnumAuthorityMode",["ClientAnimatorThrottling"]="p:EnumClientAnimatorThrottlingMode",["CurrentCamera"]="p:Camera",["DistributedGameTime"]="p:number",["FallHeightEnabled"]="p:boolean",["FallenPartsDestroyHeight"]="p:number",["GetNumAwakeParts"]="m:number",["GetPhysicsThrottling"]="m:number",["GetRealPhysicsFPS"]="m:number",["GetServerTimeNow"]="m:number",["GlobalWind"]="p:Vector3",["Gravity"]="p:number",["InsertPoint"]="p:Vector3",["JoinToOutsiders"]="m:nil",["LuauTypeCheckMode"]="p:EnumLuauTypeCheckMode",["NextGenerationPhysicsSolver"]="p:EnumRolloutState",["PGSIsEnabled"]="m:boolean",["PersistentLoaded"]="e:RBXScriptSignal",["PredictiveStreamingMode"]="p:EnumPredictiveStreamingMode",["ReplicationFrequency"]="p:EnumReplicationMode",["ReplicationThroughput"]="p:EnumReplicationMode",["Retargeting"]="p:EnumAnimatorRetargetingMode",["StreamOutBehavior"]="p:EnumStreamOutBehavior",["StreamingAdaptiveRadius"]="p:boolean",["StreamingEnabled"]="p:boolean",["StreamingIntegrityMode"]="p:EnumStreamingIntegrityMode",["StreamingMinRadius"]="p:number",["StreamingTargetRadius"]="p:number",["Terrain"]="p:Terrain",["UnjoinFromOutsiders"]="m:nil"}}
C.types["WorkspaceAnnotation"]={parent="Annotation",members={}}
C.types["WorldModel"]={parent="WorldRoot",members={["UseWorkspaceCollisionGroups"]="p:boolean"}}
C.types["WorldRoot"]={parent="Model",members={["ArePartsTouchingOthers"]="m:boolean",["Blockcast"]="m:RaycastResult",["BulkMoveTo"]="m:nil",["CollisionGroupSetCollidable"]="m:nil",["CollisionGroupsAreCollidable"]="m:boolean",["FindPartOnRay"]="m:?",["FindPartOnRayWithIgnoreList"]="m:?",["FindPartOnRayWithWhitelist"]="m:?",["FindPartsInRegion3"]="m:?",["FindPartsInRegion3WithIgnoreList"]="m:?",["FindPartsInRegion3WithWhiteList"]="m:?",["GetMaxCollisionGroups"]="m:number",["GetPartBoundsInBox"]="m:?",["GetPartBoundsInRadius"]="m:?",["GetPartsInPart"]="m:?",["GetRegisteredCollisionGroups"]="m:?",["IsCollisionGroupRegistered"]="m:boolean",["IsRegion3Empty"]="m:boolean",["IsRegion3EmptyWithIgnoreList"]="m:boolean",["Raycast"]="m:RaycastResult",["RegisterCollisionGroup"]="m:nil",["RenameCollisionGroup"]="m:nil",["Shapecast"]="m:RaycastResult",["Spherecast"]="m:RaycastResult",["UnregisterCollisionGroup"]="m:nil",["findPartOnRay"]="m:?",["findPartsInRegion3"]="m:?"}}
C.types["WrapContentProvider"]={parent="CacheableContentProvider",members={}}
C.types["WrapDeformer"]={parent="BaseWrap",members={["CreateEditableMeshAsync"]="m:EditableMesh",["GetDeformedCFrameAsync"]="m:CFrame",["SetCageMeshContent"]="m:nil"}}
C.types["WrapLayer"]={parent="BaseWrap",members={["AutoSkin"]="p:EnumWrapLayerAutoSkin",["BindOffset"]="p:CFrame",["Enabled"]="p:boolean",["NonUniformScaleContent"]="p:Content",["Order"]="p:number",["ReferenceMeshContent"]="p:Content",["ReferenceMeshId"]="p:ContentId",["ReferenceOrigin"]="p:CFrame",["ReferenceOriginWorld"]="p:CFrame",["RotateUniformScaleContent"]="p:Content",["TargetShaping"]="p:number",["UniformScaleContent"]="p:Content"}}
C.types["WrapTarget"]={parent="BaseWrap",members={["CreateTextureInCageSpaceAsync"]="m:EditableImage",["CreateTextureInTargetSpaceAsync"]="m:EditableImage"}}
C.types["WrapTextureTransfer"]={parent="Instance",members={["PrepareProjectionMeshDataAsync"]="m:nil",["ReferenceCageMeshContent"]="p:Content",["UVMaxBound"]="p:Vector2",["UVMinBound"]="p:Vector2"}}
C.libraries["Axes"]={["new"]=true}
C.libraries["BrickColor"]={["Black"]=true,["Blue"]=true,["DarkGray"]=true,["Gray"]=true,["Green"]=true,["Random"]=true,["Red"]=true,["White"]=true,["Yellow"]=true,["new"]=true,["palette"]=true,["random"]=true}
C.libraries["CFrame"]={["Angles"]=true,["fromAxisAngle"]=true,["fromEulerAngles"]=true,["fromEulerAnglesXYZ"]=true,["fromEulerAnglesYXZ"]=true,["fromMatrix"]=true,["fromOrientation"]=true,["fromRotationBetweenVectors"]=true,["identity"]=true,["lookAlong"]=true,["lookAt"]=true,["new"]=true}
C.libraries["CatalogSearchParams"]={["new"]=true}
C.libraries["Color3"]={["fromHSV"]=true,["fromHex"]=true,["fromRGB"]=true,["new"]=true,["toHSV"]=true}
C.libraries["ColorSequence"]={["new"]=true}
C.libraries["ColorSequenceKeypoint"]={["new"]=true}
C.libraries["Content"]={["fromAssetId"]=true,["fromObject"]=true,["fromUri"]=true,["none"]=true}
C.libraries["DateTime"]={["fromIsoDate"]=true,["fromLocalTime"]=true,["fromUniversalTime"]=true,["fromUnixTimestamp"]=true,["fromUnixTimestampMillis"]=true,["now"]=true}
C.libraries["DockWidgetPluginGuiInfo"]={["new"]=true}
C.libraries["Faces"]={["new"]=true}
C.libraries["FloatCurveKey"]={["new"]=true}
C.libraries["Font"]={["fromEnum"]=true,["fromId"]=true,["fromName"]=true,["new"]=true}
C.libraries["Instance"]={["fromExisting"]=true,["new"]=true}
C.libraries["InstanceHandle"]={["new"]=true}
C.libraries["NumberRange"]={["new"]=true}
C.libraries["NumberSequence"]={["new"]=true}
C.libraries["NumberSequenceKeypoint"]={["new"]=true}
C.libraries["OverlapParams"]={["new"]=true}
C.libraries["Path2DControlPoint"]={["new"]=true}
C.libraries["PathWaypoint"]={["new"]=true}
C.libraries["PhysicalProperties"]={["new"]=true}
C.libraries["Random"]={["new"]=true}
C.libraries["Ray"]={["new"]=true}
C.libraries["RaycastParams"]={["new"]=true}
C.libraries["Rect"]={["new"]=true}
C.libraries["Region3"]={["new"]=true}
C.libraries["Region3int16"]={["new"]=true}
C.libraries["RotationCurveKey"]={["new"]=true}
C.libraries["Secret"]={}
C.libraries["SecurityCapabilities"]={["fromCurrent"]=true,["new"]=true}
C.libraries["SharedTable"]={["clear"]=true,["clone"]=true,["cloneAndFreeze"]=true,["increment"]=true,["isFrozen"]=true,["new"]=true,["size"]=true,["update"]=true}
C.libraries["TweenInfo"]={["new"]=true}
C.libraries["UDim"]={["new"]=true}
C.libraries["UDim2"]={["fromOffset"]=true,["fromScale"]=true,["new"]=true}
C.libraries["User"]={["fromId"]=true,["fromString"]=true}
C.libraries["ValueCurveKey"]={["new"]=true}
C.libraries["Vector2"]={["max"]=true,["min"]=true,["new"]=true,["one"]=true,["xAxis"]=true,["yAxis"]=true,["zero"]=true}
C.libraries["Vector2int16"]={["new"]=true}
C.libraries["Vector3"]={["FromAxis"]=true,["FromNormalId"]=true,["fromAxis"]=true,["fromNormalId"]=true,["max"]=true,["min"]=true,["new"]=true,["one"]=true,["xAxis"]=true,["yAxis"]=true,["zAxis"]=true,["zero"]=true}
C.libraries["Vector3int16"]={["new"]=true}
C.libraries["bit32"]={["arshift"]=true,["band"]=true,["bnot"]=true,["bor"]=true,["btest"]=true,["bxor"]=true,["countlz"]=true,["countrz"]=true,["extract"]=true,["lrotate"]=true,["lshift"]=true,["replace"]=true,["rrotate"]=true,["rshift"]=true}
C.libraries["buffer"]={["copy"]=true,["create"]=true,["fill"]=true,["fromstring"]=true,["len"]=true,["readbits"]=true,["readf32"]=true,["readf64"]=true,["readi16"]=true,["readi32"]=true,["readi8"]=true,["readstring"]=true,["readu16"]=true,["readu32"]=true,["readu8"]=true,["tostring"]=true,["writebits"]=true,["writef32"]=true,["writef64"]=true,["writei16"]=true,["writei32"]=true,["writei8"]=true,["writestring"]=true,["writeu16"]=true,["writeu32"]=true,["writeu8"]=true}
C.libraries["coroutine"]={["close"]=true,["create"]=true,["isyieldable"]=true,["resume"]=true,["running"]=true,["status"]=true,["wrap"]=true,["yield"]=true}
C.libraries["debug"]={["getmemorycategory"]=true,["info"]=true,["profilebegin"]=true,["profileend"]=true,["resetmemorycategory"]=true,["setmemorycategory"]=true,["traceback"]=true}
C.libraries["math"]={["abs"]=true,["acos"]=true,["asin"]=true,["atan"]=true,["atan2"]=true,["ceil"]=true,["clamp"]=true,["cos"]=true,["cosh"]=true,["deg"]=true,["exp"]=true,["floor"]=true,["fmod"]=true,["frexp"]=true,["ldexp"]=true,["log"]=true,["log10"]=true,["max"]=true,["min"]=true,["modf"]=true,["noise"]=true,["pow"]=true,["rad"]=true,["random"]=true,["randomseed"]=true,["round"]=true,["sign"]=true,["sin"]=true,["sinh"]=true,["sqrt"]=true,["tan"]=true,["tanh"]=true}
C.libraries["os"]={["clock"]=true,["date"]=true,["difftime"]=true,["time"]=true}
C.libraries["string"]={["byte"]=true,["char"]=true,["find"]=true,["format"]=true,["gmatch"]=true,["gsub"]=true,["len"]=true,["lower"]=true,["match"]=true,["pack"]=true,["packsize"]=true,["rep"]=true,["reverse"]=true,["split"]=true,["sub"]=true,["unpack"]=true,["upper"]=true}
C.libraries["table"]={["clear"]=true,["clone"]=true,["concat"]=true,["create"]=true,["find"]=true,["freeze"]=true,["getn"]=true,["insert"]=true,["isfrozen"]=true,["maxn"]=true,["move"]=true,["pack"]=true,["remove"]=true,["sort"]=true,["unpack"]=true}
C.libraries["task"]={["cancel"]=true,["defer"]=true,["delay"]=true,["desynchronize"]=true,["spawn"]=true,["synchronize"]=true,["wait"]=true}
C.libraries["utf8"]={["char"]=true,["charpattern"]=true,["codepoint"]=true,["codes"]=true,["graphemes"]=true,["len"]=true,["nfcnormalize"]=true,["nfdnormalize"]=true,["offset"]=true}
C.enums["AccessModifierType"]={["Allow"]=true,["Deny"]=true}
C.enums["AccessoryType"]={["Back"]=true,["DressSkirt"]=true,["Eyebrow"]=true,["Eyelash"]=true,["Face"]=true,["Front"]=true,["Hair"]=true,["Hat"]=true,["Jacket"]=true,["LeftShoe"]=true,["Neck"]=true,["Pants"]=true,["RightShoe"]=true,["Shirt"]=true,["Shorts"]=true,["Shoulder"]=true,["Sweater"]=true,["TShirt"]=true,["Unknown"]=true,["Waist"]=true}
C.enums["ActionOnAutoResumeSync"]={["DontResume"]=true,["KeepLocal"]=true,["KeepStudio"]=true}
C.enums["ActionOnStopSync"]={["AlwaysAsk"]=true,["DeleteLocalFiles"]=true,["KeepLocalFiles"]=true}
C.enums["ActionType"]={["Draw"]=true,["Lose"]=true,["Nothing"]=true,["Pause"]=true,["Win"]=true}
C.enums["ActivePayerStatus"]={["Casual50Percent"]=true,["Intermediate35Percent"]=true,["Lapsed"]=true,["Never"]=true,["Top15Percent"]=true,["Unknown"]=true}
C.enums["ActuatorRelativeTo"]={["Attachment0"]=true,["Attachment1"]=true,["World"]=true}
C.enums["ActuatorType"]={["Motor"]=true,["None"]=true,["Servo"]=true}
C.enums["AdAvailabilityResult"]={["DeviceIneligible"]=true,["ExperienceIneligible"]=true,["InternalError"]=true,["IsAvailable"]=true,["NoFill"]=true,["PlayerIneligible"]=true,["PublisherIneligible"]=true}
C.enums["AdEventType"]={["RewardedAdGrant"]=true,["RewardedAdLoaded"]=true,["RewardedAdUnloaded"]=true,["UserCompletedVideo"]=true,["VideoLoaded"]=true,["VideoRemoved"]=true}
C.enums["AdFormat"]={["RewardedVideo"]=true}
C.enums["AdShape"]={["HorizontalRectangle"]=true}
C.enums["AdTeleportMethod"]={["InGameMenuBackButton"]=true,["PortalForward"]=true,["UIBackButton"]=true,["Undefined"]=true}
C.enums["AdUIEventType"]={["AdLabelClicked"]=true,["CloseButtonClicked"]=true,["FullscreenButtonClicked"]=true,["PauseButtonClicked"]=true,["PauseEventTriggered"]=true,["PlayButtonClicked"]=true,["PlayEventTriggered"]=true,["VolumeButtonClicked"]=true,["WhyThisAdClicked"]=true}
C.enums["AdUIType"]={["Image"]=true,["None"]=true,["Video"]=true}
C.enums["AdUnitStatus"]={["Active"]=true,["Inactive"]=true}
C.enums["AdornCullingMode"]={["Automatic"]=true,["Never"]=true}
C.enums["AdornShading"]={["AlwaysOnTop"]=true,["Default"]=true,["Shaded"]=true,["XRay"]=true,["XRayShaded"]=true}
C.enums["AgeCheckStatus"]={["Checked"]=true,["Unchecked"]=true}
C.enums["AlignType"]={["AllAxes"]=true,["Parallel"]=true,["Perpendicular"]=true,["PrimaryAxisLookAt"]=true,["PrimaryAxisParallel"]=true,["PrimaryAxisPerpendicular"]=true}
C.enums["AlphaMode"]={["Opaque"]=true,["Overlay"]=true,["TintMask"]=true,["Transparency"]=true}
C.enums["AnalyticsCustomFieldKeys"]={["CustomField01"]=true,["CustomField02"]=true,["CustomField03"]=true}
C.enums["AnalyticsEconomyAction"]={["Acquire"]=true,["Default"]=true,["Spend"]=true}
C.enums["AnalyticsEconomyFlowType"]={["Sink"]=true,["Source"]=true}
C.enums["AnalyticsEconomyTransactionType"]={["ContextualPurchase"]=true,["Gameplay"]=true,["IAP"]=true,["Onboarding"]=true,["Shop"]=true,["TimedReward"]=true}
C.enums["AnalyticsLogLevel"]={["Debug"]=true,["Error"]=true,["Fatal"]=true,["Information"]=true,["Trace"]=true,["Warning"]=true}
C.enums["AnalyticsProgressionStatus"]={["Abandon"]=true,["Begin"]=true,["Complete"]=true,["Default"]=true,["Fail"]=true}
C.enums["AnalyticsProgressionType"]={["Complete"]=true,["Custom"]=true,["Fail"]=true,["Start"]=true}
C.enums["AnimatedImageScaleType"]={["Crop"]=true,["Fit"]=true,["Stretch"]=true,["Tile"]=true}
C.enums["AnimationClipFromVideoStatus"]={["Cancelled"]=true,["ErrorGeneric"]=true,["ErrorMultiplePeople"]=true,["ErrorNoPersonDetected"]=true,["ErrorUploadingVideo"]=true,["ErrorVideoTooLong"]=true,["ErrorVideoUnstable"]=true,["Initializing"]=true,["Pending"]=true,["Processing"]=true,["Success"]=true,["Timeout"]=true}
C.enums["AnimationNodeBlend2DInputMode"]={["Cartesian"]=true,["Polar"]=true}
C.enums["AnimationNodeBlendMode"]={["Add"]=true,["Over"]=true,["Subtract"]=true}
C.enums["AnimationNodeInterruptible"]={["Always"]=true,["Finished"]=true,["Trigger"]=true}
C.enums["AnimationNodePhaseSync"]={["Synced"]=true,["Unsynced"]=true}
C.enums["AnimationNodePlayMode"]={["Loop"]=true,["OnceAndHold"]=true,["OnceAndReset"]=true,["PingPong"]=true}
C.enums["AnimationNodeTransitionType"]={["CrossFade"]=true,["DeadBlend"]=true,["InertialBlend"]=true}
C.enums["AnimationNodeTransitionWhen"]={["BeforeFinished"]=true,["Finished"]=true}
C.enums["AnimationNodeType"]={["AddNode"]=true,["Blend1DNode"]=true,["Blend2DNode"]=true,["ClipNode"]=true,["CompositeNode"]=true,["GraphOutput"]=true,["InvalidNode"]=true,["MaskNode"]=true,["OneShotNode"]=true,["OverNode"]=true,["PrioritySelectNode"]=true,["RandomSequenceNode"]=true,["SelectNode"]=true,["SequenceNode"]=true,["SpeedNode"]=true,["StateMachineNode"]=true,["SubtractNode"]=true}
C.enums["AnimationNodeWaitFor"]={["Finished"]=true,["Trigger"]=true}
C.enums["AnimationPriority"]={["Action"]=true,["Action2"]=true,["Action3"]=true,["Action4"]=true,["Core"]=true,["Idle"]=true,["Movement"]=true}
C.enums["AnimationValueNodeType"]={["Expression"]=true,["FeatureMatching"]=true,["Invalid"]=true}
C.enums["AnimatorRetargetingMode"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["AnnotationChannelContentPreference"]={["All"]=true,["None"]=true,["Unknown"]=true}
C.enums["AnnotationEditingMode"]={["None"]=true,["PlacingNew"]=true,["WritingNew"]=true}
C.enums["AnnotationPlaceContentPreference"]={["All"]=true,["MentionsAndReplies"]=true,["None"]=true,["Unknown"]=true}
C.enums["AnnotationRequestStatus"]={["ErrorInternalFailure"]=true,["ErrorModerated"]=true,["ErrorNotFound"]=true,["Loading"]=true,["Success"]=true}
C.enums["AnnotationRequestType"]={["Create"]=true,["Delete"]=true,["Edit"]=true,["Resolve"]=true,["Unknown"]=true}
C.enums["AntiAliasing"]={["Disabled"]=true,["Enabled"]=true}
C.enums["AppLifecycleManagerState"]={["Active"]=true,["Detached"]=true,["Hidden"]=true,["Inactive"]=true}
C.enums["AppShellActionType"]={["AvatarEditorPageLoaded"]=true,["CampaignPageLoaded"]=true,["GamePageLoaded"]=true,["HomePageInteractive"]=true,["HomePageLoaded"]=true,["None"]=true,["OpenApp"]=true,["ReadConversation"]=true,["TapAvatarTab"]=true,["TapCampaignPageTab"]=true,["TapChatTab"]=true,["TapConversationEntry"]=true,["TapGamePageTab"]=true,["TapHomePageTab"]=true}
C.enums["AppShellFeature"]={["AvatarEditor"]=true,["Chat"]=true,["GamePage"]=true,["HomePage"]=true,["Landing"]=true,["More"]=true,["None"]=true,["WatchPage"]=true}
C.enums["AppUpdateStatus"]={["Available"]=true,["AvailableBetaProgram"]=true,["AvailableBoundChannel"]=true,["Failed"]=true,["NotAvailable"]=true,["NotSupported"]=true,["Unknown"]=true}
C.enums["ApplyShadowMode"]={["Shape"]=true,["Text"]=true}
C.enums["ApplyStrokeMode"]={["Border"]=true,["Contextual"]=true}
C.enums["AspectType"]={["FitWithinMaxSize"]=true,["ScaleWithParentSize"]=true}
C.enums["AssetCreatorType"]={["Group"]=true,["User"]=true}
C.enums["AssetFetchStatus"]={["Failure"]=true,["Loading"]=true,["None"]=true,["Success"]=true,["TimedOut"]=true}
C.enums["AssetRepresentation"]={["FullLength"]=true,["ShortPreview"]=true}
C.enums["AssetType"]={["AnimatedImage"]=true,["Animation"]=true,["Audio"]=true,["AvatarBackground"]=true,["BackAccessory"]=true,["Badge"]=true,["ClimbAnimation"]=true,["ComputeFunction"]=true,["DeathAnimation"]=true,["Decal"]=true,["DressSkirtAccessory"]=true,["DynamicHead"]=true,["EarAccessory"]=true,["EmoteAnimation"]=true,["EyeAccessory"]=true,["EyeMakeup"]=true,["EyebrowAccessory"]=true,["EyelashAccessory"]=true,["Face"]=true,["FaceAccessory"]=true,["FaceMakeup"]=true,["FallAnimation"]=true,["FontFamily"]=true,["FrontAccessory"]=true,["GamePass"]=true,["Gear"]=true,["HairAccessory"]=true,["Hat"]=true,["Head"]=true,["IdleAnimation"]=true,["Image"]=true,["JacketAccessory"]=true,["JumpAnimation"]=true,["LeftArm"]=true,["LeftLeg"]=true,["LeftShoeAccessory"]=true,["LipMakeup"]=true,["Lua"]=true,["Mesh"]=true,["MeshPart"]=true,["Model"]=true,["MoodAnimation"]=true,["NeckAccessory"]=true,["Package"]=true,["Pants"]=true,["PantsAccessory"]=true,["Place"]=true,["Plugin"]=true,["PoseAnimation"]=true,["RightArm"]=true,["RightLeg"]=true,["RightShoeAccessory"]=true,["RunAnimation"]=true,["Shirt"]=true,["ShirtAccessory"]=true,["ShortsAccessory"]=true,["ShoulderAccessory"]=true,["SpawnEffect"]=true,["SweaterAccessory"]=true,["SwimAnimation"]=true,["TShirt"]=true,["TShirtAccessory"]=true,["TextDocument"]=true,["Torso"]=true,["Video"]=true,["WaistAccessory"]=true,["WalkAnimation"]=true}
C.enums["AssetTypeVerification"]={["Always"]=true,["ClientOnly"]=true,["Default"]=true}
C.enums["AudioApiRollout"]={["Automatic"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["AudioCaptureMode"]={}
C.enums["AudioChannelLayout"]={["Mono"]=true,["Quad"]=true,["Stereo"]=true,["Surround_5"]=true,["Surround_5_1"]=true,["Surround_7_1"]=true,["Surround_7_1_4"]=true}
C.enums["AudioFilterType"]={["Bandpass"]=true,["HighShelf"]=true,["Highpass12dB"]=true,["Highpass24dB"]=true,["Highpass48dB"]=true,["LowShelf"]=true,["Lowpass12dB"]=true,["Lowpass24dB"]=true,["Lowpass48dB"]=true,["Lowpass6dB"]=true,["Notch"]=true,["Peak"]=true}
C.enums["AudioPositionType"]={["Instance"]=true,["Parent"]=true}
C.enums["AudioSampleFormat"]={["Float32"]=true,["Int16"]=true}
C.enums["AudioSimulationFidelity"]={["Automatic"]=true,["None"]=true}
C.enums["AudioSortType"]={["LongestToShortest"]=true,["MostUsed"]=true,["RecentlyCreated"]=true,["Relevance"]=true,["ShortestToLongest"]=true,["Trending"]=true}
C.enums["AudioSubType"]={["Music"]=true,["SoundEffect"]=true}
C.enums["AudioWindowSize"]={["Large"]=true,["Medium"]=true,["Small"]=true}
C.enums["AuthorityMode"]={["Automatic"]=true,["Server"]=true}
C.enums["AutoIndentRule"]={["Absolute"]=true,["Off"]=true,["Relative"]=true}
C.enums["AutomaticSize"]={["None"]=true,["X"]=true,["XY"]=true,["Y"]=true}
C.enums["AvatarAssetType"]={["AvatarBackground"]=true,["BackAccessory"]=true,["ClimbAnimation"]=true,["DressSkirtAccessory"]=true,["DynamicHead"]=true,["EmoteAnimation"]=true,["EyeMakeup"]=true,["EyebrowAccessory"]=true,["EyelashAccessory"]=true,["Face"]=true,["FaceAccessory"]=true,["FaceMakeup"]=true,["FallAnimation"]=true,["FrontAccessory"]=true,["Gear"]=true,["HairAccessory"]=true,["Hat"]=true,["Head"]=true,["IdleAnimation"]=true,["JacketAccessory"]=true,["JumpAnimation"]=true,["LeftArm"]=true,["LeftLeg"]=true,["LeftShoeAccessory"]=true,["LipMakeup"]=true,["MoodAnimation"]=true,["NeckAccessory"]=true,["Pants"]=true,["PantsAccessory"]=true,["RightArm"]=true,["RightLeg"]=true,["RightShoeAccessory"]=true,["RunAnimation"]=true,["Shirt"]=true,["ShirtAccessory"]=true,["ShortsAccessory"]=true,["ShoulderAccessory"]=true,["SpawnEffect"]=true,["SweaterAccessory"]=true,["SwimAnimation"]=true,["TShirt"]=true,["TShirtAccessory"]=true,["Torso"]=true,["WaistAccessory"]=true,["WalkAnimation"]=true}
C.enums["AvatarChatServiceFeature"]={["None"]=true,["PlaceAudio"]=true,["PlaceVideo"]=true,["UniverseAudio"]=true,["UniverseVideo"]=true,["UserAudio"]=true,["UserAudioEligible"]=true,["UserBanned"]=true,["UserVerifiedForVoice"]=true,["UserVideo"]=true,["UserVideoEligible"]=true}
C.enums["AvatarContextMenuOption"]={["Chat"]=true,["Emote"]=true,["Friend"]=true,["InspectMenu"]=true}
C.enums["AvatarEffectType"]={["None"]=true,["Spawn"]=true}
C.enums["AvatarGenerationError"]={["Canceled"]=true,["DownloadFailed"]=true,["JobNotFound"]=true,["None"]=true,["Offensive"]=true,["Timeout"]=true,["Unknown"]=true}
C.enums["AvatarItemType"]={["Asset"]=true,["Bundle"]=true}
C.enums["AvatarPromptResult"]={["Failed"]=true,["PermissionDenied"]=true,["Success"]=true}
C.enums["AvatarSettingsAccessoryLimitMethod"]={["PreviewRemove"]=true,["PreviewScale"]=true,["Remove"]=true,["Scale"]=true}
C.enums["AvatarSettingsAccessoryMode"]={["CustomLimit"]=true,["PlayerChoice"]=true}
C.enums["AvatarSettingsAnimationClipsMode"]={["CustomClips"]=true,["PlayerChoice"]=true}
C.enums["AvatarSettingsAnimationPacksMode"]={["PlayerChoice"]=true,["StandardR15"]=true,["StandardR6"]=true}
C.enums["AvatarSettingsAppearanceMode"]={["CustomBody"]=true,["CustomParts"]=true,["PlayerChoice"]=true}
C.enums["AvatarSettingsBuildMode"]={["CustomBuild"]=true,["PlayerChoice"]=true}
C.enums["AvatarSettingsCharacterControllerMode"]={["LegacyHumanoid"]=true,["LuaCharacterController"]=true}
C.enums["AvatarSettingsClothingMode"]={["CustomLimit"]=true,["PlayerChoice"]=true}
C.enums["AvatarSettingsCollisionMode"]={["Default"]=true,["Legacy"]=true,["SingleCollider"]=true}
C.enums["AvatarSettingsCustomAccessoryMode"]={["CustomAccessories"]=true,["PlayerChoice"]=true}
C.enums["AvatarSettingsCustomBodyType"]={["AvatarReference"]=true,["BundleId"]=true}
C.enums["AvatarSettingsCustomClothingMode"]={["CustomClothing"]=true,["PlayerChoice"]=true}
C.enums["AvatarSettingsHitAndTouchDetectionMode"]={["UseCollider"]=true,["UseHitbox"]=true,["UseParts"]=true}
C.enums["AvatarSettingsJumpMode"]={["JumpHeight"]=true,["JumpPower"]=true}
C.enums["AvatarSettingsLegacyCollisionMode"]={["InnerBoxColliders"]=true,["R6Colliders"]=true}
C.enums["AvatarSettingsScaleMode"]={["CustomScale"]=true,["PlayerChoice"]=true}
C.enums["AvatarSettingsTouchAndQueryDetectionMode"]={["UseCollider"]=true,["UseHitbox"]=true,["UseParts"]=true}
C.enums["AvatarThumbnailCustomizationType"]={["Closeup"]=true,["FullBody"]=true}
C.enums["AvatarUnificationMode"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["Axis"]={["X"]=true,["Y"]=true,["Z"]=true}
C.enums["BasicMeshPartShape"]={["Capsule"]=true,["Cone"]=true,["RoundedBox"]=true}
C.enums["BenefitType"]={["AvatarAsset"]=true,["AvatarBundle"]=true,["DeveloperProduct"]=true}
C.enums["BinType"]={["Clone"]=true,["GameTool"]=true,["Grab"]=true,["Hammer"]=true,["Script"]=true}
C.enums["BodyPart"]={["Head"]=true,["LeftArm"]=true,["LeftLeg"]=true,["RightArm"]=true,["RightLeg"]=true,["Torso"]=true}
C.enums["BodyPartR15"]={["Head"]=true,["LeftFoot"]=true,["LeftHand"]=true,["LeftLowerArm"]=true,["LeftLowerLeg"]=true,["LeftUpperArm"]=true,["LeftUpperLeg"]=true,["LowerTorso"]=true,["RightFoot"]=true,["RightHand"]=true,["RightLowerArm"]=true,["RightLowerLeg"]=true,["RightUpperArm"]=true,["RightUpperLeg"]=true,["RootPart"]=true,["Unknown"]=true,["UpperTorso"]=true}
C.enums["BorderMode"]={["Inset"]=true,["Middle"]=true,["Outline"]=true}
C.enums["BorderStrokePosition"]={["Center"]=true,["Inner"]=true,["Outer"]=true}
C.enums["BranchStatus"]={["Archived"]=true,["Draft"]=true,["Merged"]=true,["ReadyToMerge"]=true}
C.enums["BreakReason"]={["Error"]=true,["Other"]=true,["SpecialBreakpoint"]=true,["UserBreakpoint"]=true}
C.enums["BreakpointRemoveReason"]={["Requested"]=true,["ScriptChanged"]=true,["ScriptRemoved"]=true}
C.enums["BulkMoveMode"]={["FireAllEvents"]=true,["FireCFrameChanged"]=true}
C.enums["BundleType"]={["Animations"]=true,["BodyParts"]=true,["DynamicHead"]=true,["DynamicHeadAvatar"]=true,["Shoes"]=true}
C.enums["Button"]={["Dismount"]=true,["Jump"]=true}
C.enums["ButtonStyle"]={["Custom"]=true,["RobloxButton"]=true,["RobloxButtonDefault"]=true,["RobloxRoundButton"]=true,["RobloxRoundDefaultButton"]=true,["RobloxRoundDropdownButton"]=true}
C.enums["CageType"]={["Inner"]=true,["Outer"]=true}
C.enums["CameraMode"]={["Classic"]=true,["LockFirstPerson"]=true}
C.enums["CameraNavigationModel"]={["IndustryCompatible"]=true,["Roblox"]=true}
C.enums["CameraPanMode"]={["Classic"]=true,["EdgeBump"]=true}
C.enums["CameraRotateCursorLock"]={["BothModes"]=true,["FpsOnly"]=true,["Never"]=true}
C.enums["CameraSpeedAdjustBinding"]={["AltScroll"]=true,["None"]=true,["RmbScroll"]=true}
C.enums["CameraType"]={["Attach"]=true,["Custom"]=true,["Fixed"]=true,["Follow"]=true,["Orbital"]=true,["Scriptable"]=true,["Track"]=true,["Watch"]=true}
C.enums["CanCollaborateError"]={["AgeVerificationCountryBlocked"]=true,["Invalid"]=true,["None"]=true,["NotAgeVerified"]=true,["NotAuthorized"]=true,["NotFound"]=true,["OtherCollaboratorSettingsPreventTrust"]=true,["OtherUserCannotCollaborate"]=true,["OutsideAgeBucket"]=true,["OutsideAgeBucketTcPc"]=true,["OutsideOwnerAgeBucket"]=true,["PCBlock"]=true,["TooManyCollaborators"]=true}
C.enums["CaptureGalleryPermission"]={["ReadAndUpload"]=true}
C.enums["CaptureType"]={["Screenshot"]=true,["Video"]=true}
C.enums["CatalogCategoryFilter"]={["Collectibles"]=true,["CommunityCreations"]=true,["Featured"]=true,["None"]=true,["Premium"]=true,["Recommended"]=true}
C.enums["CatalogSortAggregation"]={["AllTime"]=true,["Past12Hours"]=true,["Past3Days"]=true,["PastDay"]=true,["PastMonth"]=true,["PastWeek"]=true}
C.enums["CatalogSortType"]={["Bestselling"]=true,["MostFavorited"]=true,["PriceHighToLow"]=true,["PriceLowToHigh"]=true,["RecentlyCreated"]=true,["Relevance"]=true}
C.enums["CellBlock"]={["CornerWedge"]=true,["HorizontalWedge"]=true,["InverseCornerWedge"]=true,["Solid"]=true,["VerticalWedge"]=true}
C.enums["CellMaterial"]={["Aluminum"]=true,["Asphalt"]=true,["BluePlastic"]=true,["Brick"]=true,["Cement"]=true,["CinderBlock"]=true,["Empty"]=true,["Gold"]=true,["Granite"]=true,["Grass"]=true,["Gravel"]=true,["Iron"]=true,["MossyStone"]=true,["RedPlastic"]=true,["Sand"]=true,["Water"]=true,["WoodLog"]=true,["WoodPlank"]=true}
C.enums["CellOrientation"]={["NegX"]=true,["NegZ"]=true,["X"]=true,["Z"]=true}
C.enums["CenterDialogType"]={["ModalDialog"]=true,["PlayerInitiatedDialog"]=true,["QuitDialog"]=true,["UnsolicitedDialog"]=true}
C.enums["CharacterControlMode"]={["Default"]=true,["Legacy"]=true,["LuaCharacterController"]=true,["NoCharacterController"]=true}
C.enums["ChatCallbackType"]={["OnClientFormattingMessage"]=true,["OnClientSendingMessage"]=true,["OnCreatingChatWindow"]=true,["OnServerReceivingMessage"]=true}
C.enums["ChatColor"]={["Blue"]=true,["Green"]=true,["Red"]=true,["White"]=true}
C.enums["ChatMode"]={["Menu"]=true,["TextAndMenu"]=true}
C.enums["ChatPrivacyMode"]={["AllUsers"]=true,["Friends"]=true,["NoOne"]=true}
C.enums["ChatRestrictionStatus"]={["NotRestricted"]=true,["Restricted"]=true,["Unknown"]=true}
C.enums["ChatStyle"]={["Bubble"]=true,["Classic"]=true,["ClassicAndBubble"]=true}
C.enums["ChatVersion"]={["LegacyChatService"]=true,["TextChatService"]=true}
C.enums["ClientAnimatorThrottlingMode"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["CloseReason"]={["DeveloperShutdown"]=true,["DeveloperUpdate"]=true,["Moderation"]=true,["OutOfMemory"]=true,["RobloxMaintenance"]=true,["ServerEmpty"]=true,["Unknown"]=true}
C.enums["CollaboratorStatus"]={["Editing3D"]=true,["None"]=true,["PrivateScripting"]=true,["Scripting"]=true}
C.enums["CollisionFidelity"]={["Box"]=true,["Default"]=true,["Hull"]=true,["PreciseConvexDecomposition"]=true,["Tunable"]=true}
C.enums["CommandPermission"]={["LocalUser"]=true,["Plugin"]=true}
C.enums["CompileTarget"]={["Client"]=true,["CoreScript"]=true,["CoreScriptRaw"]=true,["Studio"]=true}
C.enums["CompletionAcceptanceBehavior"]={["Insert"]=true,["InsertOnEnterReplaceOnTab"]=true,["Replace"]=true,["ReplaceOnEnterInsertOnTab"]=true}
C.enums["CompletionItemKind"]={["Class"]=true,["Color"]=true,["Constant"]=true,["Constructor"]=true,["Enum"]=true,["EnumMember"]=true,["Event"]=true,["Field"]=true,["File"]=true,["Folder"]=true,["Function"]=true,["Interface"]=true,["Keyword"]=true,["Method"]=true,["Module"]=true,["Operator"]=true,["Property"]=true,["Reference"]=true,["Snippet"]=true,["Struct"]=true,["Text"]=true,["TypeParameter"]=true,["Unit"]=true,["Value"]=true,["Variable"]=true}
C.enums["CompletionItemTag"]={["AddParens"]=true,["ClientServerBoundaryViolation"]=true,["CommandLinePermissions"]=true,["Deprecated"]=true,["IncorrectIndexType"]=true,["Invalidated"]=true,["PluginPermissions"]=true,["PutCursorBeforeEnd"]=true,["PutCursorInParens"]=true,["RobloxPermissions"]=true,["TypeCorrect"]=true}
C.enums["CompletionTriggerKind"]={["Invoked"]=true,["TriggerCharacter"]=true,["TriggerForIncompleteCompletions"]=true}
C.enums["CompositeValueCurveType"]={["ColorHSV"]=true,["ColorRGB"]=true,["NumberRange"]=true,["Rect"]=true,["UDim"]=true,["UDim2"]=true,["Vector2"]=true,["Vector3"]=true}
C.enums["CompressionAlgorithm"]={["Zstd"]=true}
C.enums["ComputerCameraMovementMode"]={["CameraToggle"]=true,["Classic"]=true,["Default"]=true,["Follow"]=true,["Orbital"]=true}
C.enums["ComputerMovementMode"]={["ClickToMove"]=true,["Default"]=true,["KeyboardMouse"]=true}
C.enums["ConfigSnapshotErrorState"]={["LoadFailed"]=true,["None"]=true}
C.enums["ConnectionError"]={["AlreadyConnected"]=true,["AndroidAnticheatKick"]=true,["AndroidEmulatorKick"]=true,["AndroidRootedKick"]=true,["ConnectErrors"]=true,["ConnectionBanned"]=true,["DisconnectBadhash"]=true,["DisconnectBlockedIP"]=true,["DisconnectBySecurityPolicy"]=true,["DisconnectClientFailure"]=true,["DisconnectClientRequest"]=true,["DisconnectCloudEditKick"]=true,["DisconnectCollaboratorNotAgeVerified"]=true,["DisconnectCollaboratorOwnerActionRequired"]=true,["DisconnectCollaboratorPermissionRevoked"]=true,["DisconnectCollaboratorRequestedEviction"]=true,["DisconnectCollaboratorTooManyCollaborators"]=true,["DisconnectCollaboratorTrustedConnectionsRequired"]=true,["DisconnectCollaboratorTrustedConnectionsRequiredPC"]=true,["DisconnectCollaboratorUnderage"]=true,["DisconnectCollaboratorUnknownError"]=true,["DisconnectConnectionLost"]=true,["DisconnectDevMaintenance"]=true,["DisconnectDuplicatePlayer"]=true,["DisconnectDuplicateTicket"]=true,["DisconnectErrors"]=true,["DisconnectEvicted"]=true,["DisconnectHashTimeout"]=true,["DisconnectIdle"]=true,["DisconnectIllegalTeleport"]=true,["DisconnectLuaKick"]=true,["DisconnectModeratedGame"]=true,["DisconnectNewSecurityKeyMismatch"]=true,["DisconnectOnRemoteSysStats"]=true,["DisconnectOutOfMemoryKeepPlayingLeave"]=true,["DisconnectPlayerless"]=true,["DisconnectPrivateServerKickout"]=true,["DisconnectProtocolMismatch"]=true,["DisconnectRaknetErrors"]=true,["DisconnectReceivePacketError"]=true,["DisconnectReceivePacketStreamError"]=true,["DisconnectRejoin"]=true,["DisconnectRemoteAttestationBootValidationFailure"]=true,["DisconnectRemoteAttestationGeneralFailure"]=true,["DisconnectRemoteAttestationOSOutOfDate"]=true,["DisconnectRemoteAttestationTimeout"]=true,["DisconnectRemoteAttestationUnsupported"]=true,["DisconnectRobloxMaintenance"]=true,["DisconnectRomarkEndOfTest"]=true,["DisconnectSecurityKeyMismatch"]=true,["DisconnectSendPacketError"]=true,["DisconnectTimeout"]=true,["DisconnectTransportIoError"]=true,["DisconnectTransportIoInternetError"]=true,["DisconnectTransportNgtcp2Error"]=true,["DisconnectTransportProtocolError"]=true,["DisconnectTransportQuicError"]=true,["DisconnectTransportRnaError"]=true,["DisconnectVerboselyModeratedGame"]=true,["DisconnectWrongVersion"]=true,["DisconnectionNotification"]=true,["IPRecentlyConnected"]=true,["IncompatibleProtocolVersion"]=true,["InvalidPassword"]=true,["NetworkInternal"]=true,["NetworkMisbehavior"]=true,["NetworkSecurity"]=true,["NetworkSend"]=true,["NetworkTimeout"]=true,["NoFreeIncomingConnections"]=true,["OK"]=true,["OurSystemRequiresSecurity"]=true,["PhantomFreeze"]=true,["PlacelaunchAgeVerificationRequired"]=true,["PlacelaunchCollaborationCoreGated"]=true,["PlacelaunchCoreGated"]=true,["PlacelaunchCreatorBan"]=true,["PlacelaunchCustomMessage"]=true,["PlacelaunchDeviceBlock"]=true,["PlacelaunchDisabled"]=true,["PlacelaunchError"]=true,["PlacelaunchErrors"]=true,["PlacelaunchFlooded"]=true,["PlacelaunchGameEnded"]=true,["PlacelaunchGameFull"]=true,["PlacelaunchHashException"]=true,["PlacelaunchHashExpired"]=true,["PlacelaunchHttpError"]=true,["PlacelaunchOtherError"]=true,["PlacelaunchParentalApprovalRequired"]=true,["PlacelaunchPartyCannotFit"]=true,["PlacelaunchRestricted"]=true,["PlacelaunchUnauthorized"]=true,["PlacelaunchUserLeft"]=true,["PlacelaunchUserPrivacyUnauthorized"]=true,["PlacelaunchVipOwnerNotPresent"]=true,["PlayerRemoved"]=true,["ReplacementReady"]=true,["ReplicatorTimeout"]=true,["ScreentimeLockoutKick"]=true,["SecurityKeyMismatch"]=true,["ServerEmpty"]=true,["ServerOutOfMemory"]=true,["ServerShutdown"]=true,["TeleportErrors"]=true,["TeleportFailure"]=true,["TeleportFlooded"]=true,["TeleportGameEnded"]=true,["TeleportGameFull"]=true,["TeleportGameNotFound"]=true,["TeleportIsTeleporting"]=true,["TeleportUnauthorized"]=true,["TransportErrors"]=true,["Unknown"]=true}
C.enums["ConnectionState"]={["Connected"]=true,["Disconnected"]=true}
C.enums["ContentSourceType"]={["None"]=true,["Object"]=true,["Opaque"]=true,["Uri"]=true}
C.enums["ContextActionPriority"]={["High"]=true,["Low"]=true,["Medium"]=true}
C.enums["ContextActionResult"]={["Pass"]=true,["Sink"]=true}
C.enums["ControlMode"]={["Classic"]=true,["MouseLockSwitch"]=true}
C.enums["CoreGuiType"]={["All"]=true,["AvatarSwitcher"]=true,["Backpack"]=true,["Captures"]=true,["Chat"]=true,["EmotesMenu"]=true,["ExperienceShop"]=true,["Health"]=true,["PlayerList"]=true,["SelfView"]=true}
C.enums["CreateAssetResult"]={["PermissionDenied"]=true,["Success"]=true,["Unknown"]=true,["UploadFailed"]=true}
C.enums["CreateContentResult"]={["PermissionDenied"]=true,["StorageLimitExceeded"]=true,["Success"]=true,["Unknown"]=true,["UploadFailed"]=true}
C.enums["CreateOutfitFailure"]={["InvalidName"]=true,["Other"]=true,["OutfitLimitReached"]=true}
C.enums["CreatorType"]={["Group"]=true,["User"]=true}
C.enums["CreatorTypeFilter"]={["All"]=true,["Group"]=true,["User"]=true}
C.enums["CurrencyType"]={["Default"]=true,["Robux"]=true,["Tix"]=true}
C.enums["CustomCameraMode"]={["Classic"]=true,["Default"]=true,["Follow"]=true}
C.enums["DataModelChangeType"]={["Add"]=true,["AddPackage"]=true,["Modify"]=true,["Remove"]=true}
C.enums["DataModelExtractorFileType"]={["FirstSlice"]=true,["NonFirstSlice"]=true,["PlaceFile"]=true}
C.enums["DataStoreRequestType"]={["GetAsync"]=true,["GetSortedAsync"]=true,["GetVersionAsync"]=true,["ListAsync"]=true,["OnUpdate"]=true,["OrderedList"]=true,["OrderedRead"]=true,["OrderedRemove"]=true,["OrderedWrite"]=true,["RemoveVersionAsync"]=true,["SetIncrementAsync"]=true,["SetIncrementSortedAsync"]=true,["StandardList"]=true,["StandardRead"]=true,["StandardRemove"]=true,["StandardWrite"]=true,["UpdateAsync"]=true}
C.enums["DebugBreakModeType"]={["Always"]=true,["Never"]=true,["Unhandled"]=true}
C.enums["DebuggerEndReason"]={["ClientRequest"]=true,["ConfigurationFailed"]=true,["Disconnected"]=true,["InvalidHost"]=true,["RpcError"]=true,["ServerProtocolMismatch"]=true,["ServerShutdown"]=true,["Timeout"]=true}
C.enums["DebuggerExceptionBreakMode"]={["Always"]=true,["Never"]=true,["Unhandled"]=true}
C.enums["DebuggerFrameType"]={["C"]=true,["Lua"]=true}
C.enums["DebuggerPauseReason"]={["Breakpoint"]=true,["Entrypoint"]=true,["Exception"]=true,["Requested"]=true,["SingleStep"]=true,["Unknown"]=true}
C.enums["DebuggerResumeType"]={["Resume"]=true,["StepInto"]=true,["StepOut"]=true,["StepOver"]=true}
C.enums["DebuggerStatus"]={["ConnectionClosed"]=true,["ConnectionLost"]=true,["InternalError"]=true,["InvalidArgument"]=true,["InvalidResponse"]=true,["InvalidState"]=true,["RpcError"]=true,["Success"]=true,["Timeout"]=true}
C.enums["DefaultScriptSyncFileType"]={["Lua"]=true,["Luau"]=true}
C.enums["DevCameraOcclusionMode"]={["Invisicam"]=true,["Zoom"]=true}
C.enums["DevComputerCameraMovementMode"]={["CameraToggle"]=true,["Classic"]=true,["Follow"]=true,["Orbital"]=true,["UserChoice"]=true}
C.enums["DevComputerMovementMode"]={["ClickToMove"]=true,["KeyboardMouse"]=true,["Scriptable"]=true,["UserChoice"]=true}
C.enums["DevTouchCameraMovementMode"]={["Classic"]=true,["Follow"]=true,["Orbital"]=true,["UserChoice"]=true}
C.enums["DevTouchMovementMode"]={["ClickToMove"]=true,["DPad"]=true,["DynamicThumbstick"]=true,["Scriptable"]=true,["Thumbpad"]=true,["Thumbstick"]=true,["UserChoice"]=true}
C.enums["DeveloperMemoryTag"]={["Animation"]=true,["BaseParts"]=true,["GeometryCSG"]=true,["GraphicsMeshParts"]=true,["GraphicsParticles"]=true,["GraphicsParts"]=true,["GraphicsSlimModels"]=true,["GraphicsSolidModels"]=true,["GraphicsSpatialHash"]=true,["GraphicsTerrain"]=true,["GraphicsTexture"]=true,["GraphicsTextureCharacter"]=true,["Gui"]=true,["HttpCache"]=true,["Instances"]=true,["Internal"]=true,["LuaHeap"]=true,["Navigation"]=true,["PhysicsCollision"]=true,["Script"]=true,["Signals"]=true,["Sounds"]=true,["StreamingSounds"]=true,["TerrainVoxels"]=true}
C.enums["DeviceFeatureType"]={["DeviceCapture"]=true,["InExperienceFAE"]=true}
C.enums["DeviceForm"]={["Console"]=true,["Desktop"]=true,["Phone"]=true,["Tablet"]=true,["VR"]=true}
C.enums["DeviceLevel"]={["High"]=true,["Low"]=true,["Medium"]=true}
C.enums["DeviceSimulatorScalingMode"]={["ActualResolution"]=true,["FitToWindow"]=true,["ScaleToPhysicalSize"]=true}
C.enums["DeviceType"]={["Desktop"]=true,["Phone"]=true,["TV"]=true,["Tablet"]=true,["Unknown"]=true}
C.enums["DialogBehaviorType"]={["MultiplePlayers"]=true,["SinglePlayer"]=true}
C.enums["DialogPurpose"]={["Help"]=true,["Quest"]=true,["Shop"]=true}
C.enums["DialogTone"]={["Enemy"]=true,["Friendly"]=true,["Neutral"]=true}
C.enums["DigitsRigDescriptionSide"]={["Left"]=true,["None"]=true,["Right"]=true}
C.enums["DiscountType"]={["Uncategorized"]=true}
C.enums["DisplayScalingMode"]={["Default"]=true,["Legacy"]=true,["Responsive"]=true}
C.enums["DisplaySize"]={["Large"]=true,["Medium"]=true,["Small"]=true}
C.enums["DistanceAttenuationMode"]={["Custom"]=true,["Inverse"]=true,["InverseTapered"]=true,["Linear"]=true,["LinearSquared"]=true}
C.enums["DomainType"]={["Experience"]=true,["Global"]=true,["Group"]=true,["OAuth"]=true}
C.enums["DominantAxis"]={["Height"]=true,["Width"]=true}
C.enums["DraftStatusCode"]={["DraftCommitted"]=true,["DraftOutdated"]=true,["OK"]=true,["ScriptRemoved"]=true}
C.enums["DragDetectorDragStyle"]={["BestForDevice"]=true,["RotateAxis"]=true,["RotateTrackball"]=true,["Scriptable"]=true,["TranslateLine"]=true,["TranslateLineOrPlane"]=true,["TranslatePlane"]=true,["TranslatePlaneOrLine"]=true,["TranslateViewPlane"]=true}
C.enums["DragDetectorPermissionPolicy"]={["Everybody"]=true,["Nobody"]=true,["Scriptable"]=true}
C.enums["DragDetectorResponseStyle"]={["Custom"]=true,["Geometric"]=true,["Physical"]=true}
C.enums["DraggerCoordinateSpace"]={["Object"]=true,["World"]=true}
C.enums["DraggerMovementMode"]={["Geometric"]=true,["Physical"]=true}
C.enums["DraggingScrollBar"]={["Horizontal"]=true,["None"]=true,["Vertical"]=true}
C.enums["EasingDirection"]={["In"]=true,["InOut"]=true,["Out"]=true}
C.enums["EasingStyle"]={["Back"]=true,["Bezier"]=true,["Bounce"]=true,["Circular"]=true,["Cubic"]=true,["Elastic"]=true,["Exponential"]=true,["Linear"]=true,["Quad"]=true,["Quart"]=true,["Quint"]=true,["Sine"]=true,["Spring"]=true}
C.enums["EditableStatus"]={["Allowed"]=true,["Disallowed"]=true,["Unknown"]=true}
C.enums["ElasticBehavior"]={["Always"]=true,["Never"]=true,["WhenScrollable"]=true}
C.enums["EmitterPositionType"]={["Instance"]=true,["Parent"]=true}
C.enums["EngagementLevel"]={["High"]=true,["Inactive"]=true,["Low"]=true,["Medium"]=true,["Unknown"]=true}
C.enums["EngineFolder"]={["ClientSettings"]=true,["Logs"]=true,["Screenshots"]=true,["Videos"]=true}
C.enums["EnviromentalPhysicsThrottle"]={["Always"]=true,["DefaultAuto"]=true,["Disabled"]=true,["Skip16"]=true,["Skip2"]=true,["Skip4"]=true,["Skip8"]=true}
C.enums["ExperienceActivationStatus"]={["Active"]=true,["Lapsed"]=true,["New"]=true,["Reactivated"]=true,["Unknown"]=true}
C.enums["ExperienceAuthScope"]={["CreatorAssetsCreate"]=true,["DefaultScope"]=true}
C.enums["ExperienceEventStatus"]={["Active"]=true,["Cancelled"]=true,["Moderated"]=true,["Unknown"]=true,["Unpublished"]=true}
C.enums["ExperienceRatingResult"]={["Completed"]=true,["Dismissed"]=true,["Failed"]=true,["NotAllowed"]=true}
C.enums["ExperienceStateCaptureSelectionMode"]={["Default"]=true,["SafetyHighlightMode"]=true}
C.enums["ExperienceStateRecordingLoadMode"]={["ContiguousSlice"]=true,["NewReplay"]=true,["NoncontiguousSlice"]=true}
C.enums["ExperienceStateRecordingLoadSourceType"]={["File"]=true,["S3Url"]=true}
C.enums["ExperienceStateRecordingPlaybackMode"]={["Playing"]=true,["Rewinding"]=true,["Stopped"]=true,["Undefined"]=true}
C.enums["ExplosionType"]={["Craters"]=true,["NoCraters"]=true}
C.enums["ExternalEditorMode"]={["SystemDefault"]=true,["UserSelectedEditor"]=true}
C.enums["FACSDataLod"]={["LOD0"]=true,["LOD1"]=true,["LODCount"]=true}
C.enums["FacialAgeEstimationResultType"]={["Cancel"]=true,["Complete"]=true,["Error"]=true}
C.enums["FacialAnimationStreamingState"]={["Audio"]=true,["None"]=true,["Place"]=true,["Server"]=true,["Video"]=true}
C.enums["FacsActionUnit"]={["ChinRaiser"]=true,["ChinRaiserUpperLip"]=true,["Corrugator"]=true,["EyesLookDown"]=true,["EyesLookLeft"]=true,["EyesLookRight"]=true,["EyesLookUp"]=true,["FlatPucker"]=true,["Funneler"]=true,["JawDrop"]=true,["JawLeft"]=true,["JawRight"]=true,["LeftBrowLowerer"]=true,["LeftCheekPuff"]=true,["LeftCheekRaiser"]=true,["LeftDimpler"]=true,["LeftEyeClosed"]=true,["LeftEyeUpperLidRaiser"]=true,["LeftInnerBrowRaiser"]=true,["LeftLipCornerDown"]=true,["LeftLipCornerPuller"]=true,["LeftLipStretcher"]=true,["LeftLowerLipDepressor"]=true,["LeftNoseWrinkler"]=true,["LeftOuterBrowRaiser"]=true,["LeftUpperLipRaiser"]=true,["LipPresser"]=true,["LipsTogether"]=true,["LowerLipSuck"]=true,["MouthLeft"]=true,["MouthRight"]=true,["Pucker"]=true,["RightBrowLowerer"]=true,["RightCheekPuff"]=true,["RightCheekRaiser"]=true,["RightDimpler"]=true,["RightEyeClosed"]=true,["RightEyeUpperLidRaiser"]=true,["RightInnerBrowRaiser"]=true,["RightLipCornerDown"]=true,["RightLipCornerPuller"]=true,["RightLipStretcher"]=true,["RightLowerLipDepressor"]=true,["RightNoseWrinkler"]=true,["RightOuterBrowRaiser"]=true,["RightUpperLipRaiser"]=true,["TongueDown"]=true,["TongueOut"]=true,["TongueUp"]=true,["UpperLipSuck"]=true}
C.enums["FeatureChannelEncoding"]={["Float16"]=true,["Float32"]=true}
C.enums["FeatureMatchingSource"]={["Continuity"]=true,["Ignore"]=true,["Input"]=true}
C.enums["FeatureNormalization"]={["None"]=true,["StandardScore"]=true,["UnitL2"]=true}
C.enums["FeatureRestrictionAbuseVector"]={["Communication"]=true,["ExperienceChat"]=true}
C.enums["FeatureSelectionMode"]={["Nearest"]=true,["WeightedRandom"]=true}
C.enums["FeedbackType"]={["Feedback"]=true,["PlayerSupport"]=true}
C.enums["FieldOfViewMode"]={["Diagonal"]=true,["MaxAxis"]=true,["Vertical"]=true}
C.enums["FillDirection"]={["Horizontal"]=true,["Vertical"]=true}
C.enums["FilterErrorType"]={["BackslashNotEscapingAnything"]=true,["BadBespokeFilter"]=true,["BadName"]=true,["IncompleteOr"]=true,["IncompleteParenthesis"]=true,["InvalidDoubleStar"]=true,["InvalidTilde"]=true,["PropertyBadOperator"]=true,["PropertyDoesNotExist"]=true,["PropertyInvalidField"]=true,["PropertyInvalidValue"]=true,["PropertyUnsupportedFields"]=true,["PropertyUnsupportedProperty"]=true,["UnexpectedNameIndex"]=true,["UnexpectedToken"]=true,["UnfinishedBinaryOperator"]=true,["UnfinishedQuote"]=true,["UnknownBespokeFilter"]=true,["WildcardInProperty"]=true}
C.enums["FilterResult"]={["Accepted"]=true,["Rejected"]=true}
C.enums["FilterType"]={["Exclude"]=true,["Include"]=true}
C.enums["FinishRecordingOperation"]={["Append"]=true,["Cancel"]=true,["Commit"]=true}
C.enums["FluidFidelity"]={["Automatic"]=true,["UseCollisionGeometry"]=true,["UsePreciseGeometry"]=true}
C.enums["FluidForces"]={["Default"]=true,["Experimental"]=true}
C.enums["FollowTwistBoneAxisMode"]={["Follower"]=true,["Local"]=true,["StartToEndBone"]=true}
C.enums["Font"]={["AmaticSC"]=true,["Antique"]=true,["Arcade"]=true,["Arial"]=true,["ArialBold"]=true,["Arimo"]=true,["ArimoBold"]=true,["Bangers"]=true,["Bodoni"]=true,["BuilderSans"]=true,["BuilderSansBold"]=true,["BuilderSansExtraBold"]=true,["BuilderSansMedium"]=true,["Cartoon"]=true,["Code"]=true,["Creepster"]=true,["DenkOne"]=true,["Fantasy"]=true,["Fondamento"]=true,["FredokaOne"]=true,["Garamond"]=true,["Gotham"]=true,["GothamBlack"]=true,["GothamBold"]=true,["GothamMedium"]=true,["GrenzeGotisch"]=true,["Highway"]=true,["IndieFlower"]=true,["JosefinSans"]=true,["Jura"]=true,["Kalam"]=true,["Legacy"]=true,["LuckiestGuy"]=true,["Merriweather"]=true,["Michroma"]=true,["Nunito"]=true,["Oswald"]=true,["PatrickHand"]=true,["PermanentMarker"]=true,["Roboto"]=true,["RobotoCondensed"]=true,["RobotoMono"]=true,["Sarpanch"]=true,["SciFi"]=true,["SourceSans"]=true,["SourceSansBold"]=true,["SourceSansItalic"]=true,["SourceSansLight"]=true,["SourceSansSemibold"]=true,["SpecialElite"]=true,["TitilliumWeb"]=true,["Ubuntu"]=true,["Unknown"]=true}
C.enums["FontSize"]={["Size10"]=true,["Size11"]=true,["Size12"]=true,["Size14"]=true,["Size18"]=true,["Size24"]=true,["Size28"]=true,["Size32"]=true,["Size36"]=true,["Size42"]=true,["Size48"]=true,["Size60"]=true,["Size8"]=true,["Size9"]=true,["Size96"]=true}
C.enums["FontStyle"]={["Italic"]=true,["Normal"]=true}
C.enums["FontWeight"]={["Bold"]=true,["ExtraBold"]=true,["ExtraLight"]=true,["Heavy"]=true,["Light"]=true,["Medium"]=true,["Regular"]=true,["SemiBold"]=true,["Thin"]=true}
C.enums["ForceLimitMode"]={["Magnitude"]=true,["PerAxis"]=true}
C.enums["FormFactor"]={["Brick"]=true,["Custom"]=true,["Plate"]=true,["Symmetric"]=true}
C.enums["FrameStyle"]={["ChatBlue"]=true,["ChatGreen"]=true,["ChatRed"]=true,["Custom"]=true,["DropShadow"]=true,["RobloxRound"]=true,["RobloxSquare"]=true}
C.enums["FramerateManagerMode"]={["Automatic"]=true,["Off"]=true,["On"]=true}
C.enums["FriendRequestEvent"]={["Accept"]=true,["Deny"]=true,["Issue"]=true,["Revoke"]=true}
C.enums["FriendStatus"]={["Friend"]=true,["FriendRequestReceived"]=true,["FriendRequestSent"]=true,["NotFriend"]=true,["Unknown"]=true}
C.enums["FriendsCallingEndReason"]={["Canceled"]=true,["Declined"]=true,["Failed"]=true,["LocalHangup"]=true,["Missed"]=true,["NoReason"]=true,["None"]=true,["RemoteHangup"]=true}
C.enums["FriendsCallingParticipantErrors"]={["ConnectionFailed"]=true,["None"]=true,["PermissionDenied"]=true,["PublishFailed"]=true,["Unknown"]=true}
C.enums["FriendsCallingParticipantLeaveReason"]={["Declined"]=true,["Failed"]=true,["Hangup"]=true,["Missed"]=true,["None"]=true,["Removed"]=true,["TimedOut"]=true}
C.enums["FriendsCallingParticipantStatus"]={["Declined"]=true,["Ineligible"]=true,["Invited"]=true,["Joined"]=true,["Left"]=true,["Muted"]=true,["Removed"]=true,["Ringing"]=true,["TimedOut"]=true}
C.enums["FriendsCallingPhase"]={["Active"]=true,["Ended"]=true,["Idle"]=true,["Ringing"]=true}
C.enums["FrustumStreamingMode"]={["Automatic"]=true,["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["FunctionalTestResult"]={["Error"]=true,["Passed"]=true,["Warning"]=true}
C.enums["GameAvatarType"]={["PlayerChoice"]=true,["R15"]=true,["R6"]=true}
C.enums["GameDownloadPhase"]={["CheckingGuards"]=true,["Downloading"]=true,["FetchingManifest"]=true}
C.enums["GameDownloadResult"]={["Cancelled"]=true,["LowPowerMode"]=true,["ManifestUnavailable"]=true,["Moderated"]=true,["NetworkError"]=true,["NetworkMetered"]=true,["NotEnoughSpace"]=true,["NotOnWiFi"]=true,["Success"]=true}
C.enums["GameDownloadStartResult"]={["AlreadyDownloading"]=true,["GameDownloadInProgress"]=true,["LowPowerMode"]=true,["NetworkMetered"]=true,["NotOnWiFi"]=true,["Started"]=true}
C.enums["GamepadType"]={["PS4"]=true,["PS5"]=true,["Unknown"]=true,["XboxOne"]=true}
C.enums["GearGenreSetting"]={["AllGenres"]=true,["MatchingGenreOnly"]=true}
C.enums["GearType"]={["BuildingTools"]=true,["Explosives"]=true,["MeleeWeapons"]=true,["MusicalInstruments"]=true,["NavigationEnhancers"]=true,["PowerUps"]=true,["RangedWeapons"]=true,["SocialItems"]=true,["Transport"]=true}
C.enums["GenerateMomentTextResult"]={["Failed"]=true,["Filtered"]=true,["Pending"]=true,["Success"]=true}
C.enums["Genre"]={["Adventure"]=true,["All"]=true,["Fantasy"]=true,["Funny"]=true,["Ninja"]=true,["Pirate"]=true,["Scary"]=true,["SciFi"]=true,["SkatePark"]=true,["Sports"]=true,["TownAndCity"]=true,["Tutorial"]=true,["War"]=true,["WildWest"]=true}
C.enums["GradientTileMode"]={["Clamp"]=true,["Mirror"]=true,["Repeat"]=true}
C.enums["GradientType"]={["Conical"]=true,["Elliptical"]=true,["Linear"]=true,["Radial"]=true}
C.enums["GraphicsMode"]={["Automatic"]=true,["Direct3D11"]=true,["Metal"]=true,["NoGraphics"]=true,["OpenGL"]=true,["Vulkan"]=true}
C.enums["GraphicsOptimizationMode"]={["Balanced"]=true,["Performance"]=true,["Quality"]=true}
C.enums["GroupMembershipStatus"]={["AlreadyMember"]=true,["JoinRequestPending"]=true,["Joined"]=true,["None"]=true}
C.enums["GuiNavigationDirection"]={["Backward"]=true,["Down"]=true,["Forward"]=true,["Left"]=true,["None"]=true,["Right"]=true,["Up"]=true}
C.enums["GuiState"]={["Hover"]=true,["Idle"]=true,["NonInteractable"]=true,["Press"]=true}
C.enums["GuiType"]={["Core"]=true,["CoreBillboards"]=true,["Custom"]=true,["CustomBillboards"]=true,["PlayerNameplates"]=true}
C.enums["HandlesStyle"]={["Movement"]=true,["Resize"]=true}
C.enums["HapticEffectType"]={["Custom"]=true,["GameplayCollision"]=true,["GameplayExplosion"]=true,["UIClick"]=true,["UIHover"]=true,["UINotification"]=true}
C.enums["HashAlgorithm"]={["Blake2b"]=true,["Blake3"]=true,["Md5"]=true,["Sha1"]=true,["Sha256"]=true}
C.enums["HighlightDepthMode"]={["AlwaysOnTop"]=true,["Occluded"]=true}
C.enums["HorizontalAlignment"]={["Center"]=true,["Left"]=true,["Right"]=true}
C.enums["HoverAnimateSpeed"]={["Fast"]=true,["Medium"]=true,["Slow"]=true,["VeryFast"]=true,["VerySlow"]=true}
C.enums["HttpCachePolicy"]={["DataOnly"]=true,["Default"]=true,["Full"]=true,["InternalRedirectRefresh"]=true,["None"]=true}
C.enums["HttpCompression"]={["Gzip"]=true,["None"]=true}
C.enums["HttpContentType"]={["ApplicationJson"]=true,["ApplicationUrlEncoded"]=true,["ApplicationXml"]=true,["TextPlain"]=true,["TextXml"]=true}
C.enums["HttpError"]={["Aborted"]=true,["ConnectFail"]=true,["ConnectionClosed"]=true,["CreatorEnvironmentsNotSupportedByService"]=true,["DnsResolve"]=true,["InactivityTimeout"]=true,["InvalidRangeResponse"]=true,["InvalidRedirect"]=true,["InvalidUrl"]=true,["NetFail"]=true,["OK"]=true,["OutOfMemory"]=true,["ServerProtocolError"]=true,["SslConnectFail"]=true,["SslVerificationFail"]=true,["TimedOut"]=true,["TooManyOutstandingRequests"]=true,["TooManyRedirects"]=true,["Unknown"]=true}
C.enums["HttpRequestType"]={["Analytics"]=true,["Avatar"]=true,["Chat"]=true,["Default"]=true,["Localization"]=true,["MarketplaceService"]=true,["Players"]=true}
C.enums["HumanoidCollisionType"]={["InnerBox"]=true,["OuterBox"]=true}
C.enums["HumanoidDisplayDistanceType"]={["None"]=true,["Subject"]=true,["Viewer"]=true}
C.enums["HumanoidHealthDisplayType"]={["AlwaysOff"]=true,["AlwaysOn"]=true,["DisplayWhenDamaged"]=true}
C.enums["HumanoidRigType"]={["R15"]=true,["R6"]=true}
C.enums["HumanoidStateType"]={["Climbing"]=true,["Dead"]=true,["FallingDown"]=true,["Flying"]=true,["Freefall"]=true,["GettingUp"]=true,["Jumping"]=true,["Landed"]=true,["None"]=true,["Physics"]=true,["PlatformStanding"]=true,["Ragdoll"]=true,["Running"]=true,["RunningNoPhysics"]=true,["Seated"]=true,["StrafingNoPhysics"]=true,["Swimming"]=true}
C.enums["IKCollisionsMode"]={["IncludeContactedMechanisms"]=true,["NoCollisions"]=true,["OtherMechanismsAnchored"]=true}
C.enums["IKControlConstraintSupport"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["IKControlType"]={["LookAt"]=true,["Position"]=true,["Rotation"]=true,["Transform"]=true}
C.enums["IXPLoadingStatus"]={["ErrorConnection"]=true,["ErrorInvalidUser"]=true,["ErrorJsonParse"]=true,["ErrorTimedOut"]=true,["Initialized"]=true,["None"]=true,["Pending"]=true}
C.enums["ImageAlphaType"]={["Default"]=true,["LockCanvasAlpha"]=true,["LockCanvasColor"]=true}
C.enums["ImageCombineType"]={["Add"]=true,["AlphaBlend"]=true,["BlendSourceOver"]=true,["Darken"]=true,["Difference"]=true,["HardLight"]=true,["Lighten"]=true,["Multiply"]=true,["NormalMapBlend"]=true,["Overlay"]=true,["Overwrite"]=true,["Screen"]=true,["SoftLight"]=true,["Subtract"]=true}
C.enums["InOut"]={["Center"]=true,["Edge"]=true,["Inset"]=true}
C.enums["InfoType"]={["Asset"]=true,["Bundle"]=true,["GamePass"]=true,["Product"]=true,["Subscription"]=true}
C.enums["InitialDockState"]={["Bottom"]=true,["Float"]=true,["Left"]=true,["Right"]=true,["Top"]=true}
C.enums["InputActionType"]={["Bool"]=true,["CFrame"]=true,["Direction1D"]=true,["Direction2D"]=true,["Direction3D"]=true,["ViewportPosition"]=true}
C.enums["InputBindingType"]={["Automatic"]=true,["Scriptable"]=true}
C.enums["InputSink"]={["Activate"]=true,["All"]=true,["None"]=true}
C.enums["InputType"]={["Constant"]=true,["NoInput"]=true,["Sin"]=true}
C.enums["InstanceFileSyncStatus"]={["AncestorErrored"]=true,["Errored"]=true,["NotSynced"]=true,["SyncedAsDescendant"]=true,["SyncedAsRoot"]=true}
C.enums["IntentReplicability"]={}
C.enums["IntermediateMeshGenerationResult"]={["HighQualityMesh"]=true}
C.enums["InternalVideoUsage"]={["Default"]=true,["FeatureTileAd"]=true,["HomeCarousel"]=true,["InterstitialAd"]=true,["WatchPage"]=true}
C.enums["InterpolationThrottlingMode"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["InviteState"]={["Accepted"]=true,["Declined"]=true,["Missed"]=true,["Placed"]=true}
C.enums["ItemLineAlignment"]={["Automatic"]=true,["Center"]=true,["End"]=true,["Start"]=true,["Stretch"]=true}
C.enums["JoinSource"]={["CreatedItemAttribution"]=true}
C.enums["JointCreationMode"]={["All"]=true,["None"]=true,["Surface"]=true}
C.enums["KeyCode"]={["A"]=true,["Ampersand"]=true,["Asterisk"]=true,["At"]=true,["B"]=true,["BackSlash"]=true,["Backquote"]=true,["Backspace"]=true,["Break"]=true,["ButtonA"]=true,["ButtonB"]=true,["ButtonBack"]=true,["ButtonCenter"]=true,["ButtonDown"]=true,["ButtonL1"]=true,["ButtonL2"]=true,["ButtonL3"]=true,["ButtonLeft"]=true,["ButtonR1"]=true,["ButtonR2"]=true,["ButtonR3"]=true,["ButtonRight"]=true,["ButtonSelect"]=true,["ButtonStart"]=true,["ButtonUp"]=true,["ButtonX"]=true,["ButtonY"]=true,["C"]=true,["CapsLock"]=true,["Caret"]=true,["Clear"]=true,["Colon"]=true,["Comma"]=true,["Compose"]=true,["D"]=true,["DPadDown"]=true,["DPadLeft"]=true,["DPadRight"]=true,["DPadUp"]=true,["Delete"]=true,["Dollar"]=true,["Down"]=true,["E"]=true,["Eight"]=true,["End"]=true,["Equals"]=true,["Escape"]=true,["Euro"]=true,["F"]=true,["F1"]=true,["F10"]=true,["F11"]=true,["F12"]=true,["F13"]=true,["F14"]=true,["F15"]=true,["F2"]=true,["F3"]=true,["F4"]=true,["F5"]=true,["F6"]=true,["F7"]=true,["F8"]=true,["F9"]=true,["Five"]=true,["Four"]=true,["G"]=true,["Gravity"]=true,["GreaterThan"]=true,["H"]=true,["Hash"]=true,["Help"]=true,["Home"]=true,["I"]=true,["Insert"]=true,["J"]=true,["K"]=true,["KeypadDivide"]=true,["KeypadEight"]=true,["KeypadEnter"]=true,["KeypadEquals"]=true,["KeypadFive"]=true,["KeypadFour"]=true,["KeypadMinus"]=true,["KeypadMultiply"]=true,["KeypadNine"]=true,["KeypadOne"]=true,["KeypadPeriod"]=true,["KeypadPlus"]=true,["KeypadSeven"]=true,["KeypadSix"]=true,["KeypadThree"]=true,["KeypadTwo"]=true,["KeypadZero"]=true,["L"]=true,["Left"]=true,["LeftAlt"]=true,["LeftBracket"]=true,["LeftControl"]=true,["LeftCurly"]=true,["LeftMeta"]=true,["LeftParenthesis"]=true,["LeftShift"]=true,["LeftSuper"]=true,["LessThan"]=true,["LinearAcceleration"]=true,["M"]=true,["Menu"]=true,["Minus"]=true,["Mode"]=true,["MouseBackButton"]=true,["MouseDelta"]=true,["MouseLeftButton"]=true,["MouseMiddleButton"]=true,["MouseNoButton"]=true,["MousePosition"]=true,["MouseRightButton"]=true,["MouseWheel"]=true,["MouseX"]=true,["MouseY"]=true,["N"]=true,["Nine"]=true,["None"]=true,["NumLock"]=true,["O"]=true,["One"]=true,["P"]=true,["PageDown"]=true,["PageUp"]=true,["Pause"]=true,["Percent"]=true,["Period"]=true,["Pipe"]=true,["PitchRate"]=true,["PitchTilt"]=true,["Plus"]=true,["Power"]=true,["Print"]=true,["Q"]=true,["Question"]=true,["Quote"]=true,["QuotedDouble"]=true,["R"]=true,["Return"]=true,["Right"]=true,["RightAlt"]=true,["RightBracket"]=true,["RightControl"]=true,["RightCurly"]=true,["RightMeta"]=true,["RightParenthesis"]=true,["RightShift"]=true,["RightSuper"]=true,["RollRate"]=true,["RollTilt"]=true,["RotationRate"]=true,["S"]=true,["ScrollLock"]=true,["Semicolon"]=true,["Seven"]=true,["Six"]=true,["Slash"]=true,["Space"]=true,["SpatialOrientation"]=true,["SysReq"]=true,["T"]=true,["Tab"]=true,["Three"]=true,["Thumbstick1"]=true,["Thumbstick1Down"]=true,["Thumbstick1Left"]=true,["Thumbstick1Right"]=true,["Thumbstick1Up"]=true,["Thumbstick2"]=true,["Thumbstick2Down"]=true,["Thumbstick2Left"]=true,["Thumbstick2Right"]=true,["Thumbstick2Up"]=true,["Tilde"]=true,["TouchDelta"]=true,["TouchPinch"]=true,["TouchPosition"]=true,["TrackpadPan"]=true,["TrackpadPinch"]=true,["Two"]=true,["U"]=true,["Underscore"]=true,["Undo"]=true,["Up"]=true,["V"]=true,["W"]=true,["World0"]=true,["World1"]=true,["World10"]=true,["World11"]=true,["World12"]=true,["World13"]=true,["World14"]=true,["World15"]=true,["World16"]=true,["World17"]=true,["World18"]=true,["World19"]=true,["World2"]=true,["World20"]=true,["World21"]=true,["World22"]=true,["World23"]=true,["World24"]=true,["World25"]=true,["World26"]=true,["World27"]=true,["World28"]=true,["World29"]=true,["World3"]=true,["World30"]=true,["World31"]=true,["World32"]=true,["World33"]=true,["World34"]=true,["World35"]=true,["World36"]=true,["World37"]=true,["World38"]=true,["World39"]=true,["World4"]=true,["World40"]=true,["World41"]=true,["World42"]=true,["World43"]=true,["World44"]=true,["World45"]=true,["World46"]=true,["World47"]=true,["World48"]=true,["World49"]=true,["World5"]=true,["World50"]=true,["World51"]=true,["World52"]=true,["World53"]=true,["World54"]=true,["World55"]=true,["World56"]=true,["World57"]=true,["World58"]=true,["World59"]=true,["World6"]=true,["World60"]=true,["World61"]=true,["World62"]=true,["World63"]=true,["World64"]=true,["World65"]=true,["World66"]=true,["World67"]=true,["World68"]=true,["World69"]=true,["World7"]=true,["World70"]=true,["World71"]=true,["World72"]=true,["World73"]=true,["World74"]=true,["World75"]=true,["World76"]=true,["World77"]=true,["World78"]=true,["World79"]=true,["World8"]=true,["World80"]=true,["World81"]=true,["World82"]=true,["World83"]=true,["World84"]=true,["World85"]=true,["World86"]=true,["World87"]=true,["World88"]=true,["World89"]=true,["World9"]=true,["World90"]=true,["World91"]=true,["World92"]=true,["World93"]=true,["World94"]=true,["World95"]=true,["X"]=true,["Y"]=true,["YawRate"]=true,["Z"]=true,["Zero"]=true}
C.enums["KeyCodeStringFormat"]={["Abbreviated"]=true,["Default"]=true}
C.enums["KeyInterpolationMode"]={["Constant"]=true,["Cubic"]=true,["Linear"]=true}
C.enums["KeywordFilterType"]={["Exclude"]=true,["Include"]=true}
C.enums["KnownWindow"]={["Main"]=true}
C.enums["LeftRight"]={["Center"]=true,["Left"]=true,["Right"]=true}
C.enums["LexemeType"]={["And"]=true,["Colon"]=true,["Dot"]=true,["DoubleStar"]=true,["Eof"]=true,["Equal"]=true,["GreaterThan"]=true,["GreaterThanEqual"]=true,["LeftParenthesis"]=true,["LessThan"]=true,["LessThanEqual"]=true,["Name"]=true,["Number"]=true,["Or"]=true,["QuotedString"]=true,["ReservedSpecial"]=true,["RightParenthesis"]=true,["Star"]=true,["TildeEqual"]=true}
C.enums["LightAttenuationMode"]={["Legacy"]=true,["Realistic"]=true}
C.enums["LightingStyle"]={["Realistic"]=true,["Soft"]=true}
C.enums["Limb"]={["Head"]=true,["LeftArm"]=true,["LeftLeg"]=true,["RightArm"]=true,["RightLeg"]=true,["Torso"]=true,["Unknown"]=true}
C.enums["LineJoinMode"]={["Bevel"]=true,["Miter"]=true,["Round"]=true}
C.enums["ListDisplayMode"]={["Horizontal"]=true,["Vertical"]=true}
C.enums["ListenerLocation"]={["Camera"]=true,["Character"]=true,["Default"]=true,["None"]=true}
C.enums["ListenerPositionType"]={["Instance"]=true,["Parent"]=true}
C.enums["ListenerType"]={["CFrame"]=true,["Camera"]=true,["ObjectCFrame"]=true,["ObjectPosition"]=true}
C.enums["LiveEditingAtomicUpdateResponse"]={["FailureGuidNotFound"]=true,["FailureHashMismatch"]=true,["FailureOperationIllegal"]=true,["Success"]=true}
C.enums["LiveEditingBroadcastMessageType"]={["Error"]=true,["Normal"]=true,["Warning"]=true}
C.enums["LoadCharacterLayeredClothing"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["LoadDynamicHeads"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["LocationType"]={["Camera"]=true,["Character"]=true,["ObjectPosition"]=true}
C.enums["LuauTypeCheckMode"]={["Default"]=true,["NoCheck"]=true,["Nonstrict"]=true,["Strict"]=true}
C.enums["MakeupType"]={["Eye"]=true,["Face"]=true,["Lip"]=true}
C.enums["MarketplaceBulkPurchasePromptStatus"]={["Aborted"]=true,["Completed"]=true,["Error"]=true}
C.enums["MarketplaceItemPurchaseStatus"]={["AlreadyOwned"]=true,["InsufficientMembership"]=true,["InsufficientRobux"]=true,["NotAvailableForPurchaser"]=true,["NotForSale"]=true,["PlaceInvalid"]=true,["PriceMismatch"]=true,["PurchaserIsSeller"]=true,["QuantityLimitExceeded"]=true,["QuotaExceeded"]=true,["SoldOut"]=true,["Success"]=true,["SystemError"]=true}
C.enums["MarketplaceProductType"]={["AvatarAsset"]=true,["AvatarBundle"]=true}
C.enums["MarkupKind"]={["Markdown"]=true,["PlainText"]=true}
C.enums["MatchmakingType"]={["Default"]=true,["PlayStationOnly"]=true,["XboxOnly"]=true}
C.enums["Material"]={["Air"]=true,["Asphalt"]=true,["Basalt"]=true,["Brick"]=true,["Cardboard"]=true,["Carpet"]=true,["CeramicTiles"]=true,["ClayRoofTiles"]=true,["Cobblestone"]=true,["Concrete"]=true,["CorrodedMetal"]=true,["CrackedLava"]=true,["DiamondPlate"]=true,["Fabric"]=true,["Foil"]=true,["ForceField"]=true,["Glacier"]=true,["Glass"]=true,["Granite"]=true,["Grass"]=true,["Ground"]=true,["Ice"]=true,["LeafyGrass"]=true,["Leather"]=true,["Limestone"]=true,["Marble"]=true,["Metal"]=true,["Mud"]=true,["Neon"]=true,["Pavement"]=true,["Pebble"]=true,["Plaster"]=true,["Plastic"]=true,["Rock"]=true,["RoofShingles"]=true,["Rubber"]=true,["Salt"]=true,["Sand"]=true,["Sandstone"]=true,["Slate"]=true,["SmoothPlastic"]=true,["Snow"]=true,["Water"]=true,["Wood"]=true,["WoodPlanks"]=true}
C.enums["MaterialPattern"]={["Organic"]=true,["Regular"]=true}
C.enums["MembershipType"]={["BuildersClub"]=true,["None"]=true,["OutrageousBuildersClub"]=true,["Premium"]=true,["TurboBuildersClub"]=true}
C.enums["MemoryPressure"]={["Critical"]=true,["Normal"]=true,["Severe"]=true}
C.enums["MergeResolution"]={["Manual"]=true,["None"]=true,["UseSource"]=true,["UseTarget"]=true}
C.enums["MergeStatus"]={["Loading"]=true,["Merging"]=true,["None"]=true}
C.enums["MeshAttribute"]={["Color"]=true,["Face"]=true,["Normal"]=true,["UV"]=true,["Vertex"]=true}
C.enums["MeshPartDetailLevel"]={["DistanceBased"]=true,["Level00"]=true,["Level01"]=true,["Level02"]=true,["Level03"]=true,["Level04"]=true,["Level05"]=true,["Level06"]=true,["Level07"]=true,["Level08"]=true,["Level09"]=true}
C.enums["MeshPartHeadsAndAccessories"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["MeshScaleUnit"]={["CM"]=true,["Foot"]=true,["Inch"]=true,["MM"]=true,["Meter"]=true,["Stud"]=true}
C.enums["MeshType"]={["Brick"]=true,["CornerWedge"]=true,["Cylinder"]=true,["FileMesh"]=true,["Head"]=true,["ParallelRamp"]=true,["Prism"]=true,["Pyramid"]=true,["RightAngleRamp"]=true,["Sphere"]=true,["Torso"]=true,["Wedge"]=true}
C.enums["MessageType"]={["MessageError"]=true,["MessageInfo"]=true,["MessageOutput"]=true,["MessageWarning"]=true}
C.enums["MetadataFieldType"]={["Buffer"]=true,["CFrame"]=true,["ContentId"]=true,["Float32"]=true,["Float64"]=true,["Int32"]=true,["Int64"]=true,["TagMask32"]=true,["UInt16"]=true,["UInt32"]=true,["UInt64"]=true,["UInt8"]=true,["Vector2"]=true,["Vector3"]=true}
C.enums["ModelLevelOfDetail"]={["Automatic"]=true,["Disabled"]=true,["SLIM"]=true,["StreamingMesh"]=true}
C.enums["ModelStreamingBehavior"]={["Default"]=true,["Improved"]=true,["Legacy"]=true}
C.enums["ModelStreamingMode"]={["Atomic"]=true,["Default"]=true,["Nonatomic"]=true,["Persistent"]=true,["PersistentPerPlayer"]=true}
C.enums["ModerationResultCategory"]={["Borderline"]=true,["NoViolationDetected"]=true,["ViolationDetected"]=true}
C.enums["ModerationResultLabel"]={["Bullying"]=true,["Discrimination"]=true,["HighSeverity"]=true,["Other"]=true,["Profanity"]=true,["RomanticOrSexual"]=true,["Violence"]=true}
C.enums["ModerationStatus"]={["Invalid"]=true,["NotApplicable"]=true,["NotReviewed"]=true,["ReviewedApproved"]=true,["ReviewedRejected"]=true}
C.enums["ModifierKey"]={["Alt"]=true,["Ctrl"]=true,["Meta"]=true,["Shift"]=true}
C.enums["MouseBehavior"]={["Default"]=true,["LockCenter"]=true,["LockCurrentPosition"]=true}
C.enums["MoveState"]={["AirFree"]=true,["Coasting"]=true,["Pushing"]=true,["Stopped"]=true,["Stopping"]=true}
C.enums["MuteState"]={["Muted"]=true,["Unmuted"]=true}
C.enums["NameOcclusion"]={["EnemyOcclusion"]=true,["NoOcclusion"]=true,["OccludeAll"]=true}
C.enums["NegateOperationHiddenHistory"]={["NegatedIntersection"]=true,["NegatedUnion"]=true,["None"]=true}
C.enums["NetworkOwnership"]={["Automatic"]=true,["Manual"]=true,["OnContact"]=true}
C.enums["NetworkStatus"]={["Connected"]=true,["Disconnected"]=true,["Unknown"]=true}
C.enums["NoiseType"]={["SimplexGabor"]=true}
C.enums["NormalId"]={["Back"]=true,["Bottom"]=true,["Front"]=true,["Left"]=true,["Right"]=true,["Top"]=true}
C.enums["NotificationButtonType"]={["Primary"]=true,["Secondary"]=true}
C.enums["OperationType"]={["Intersection"]=true,["Null"]=true,["Primitive"]=true,["Subtraction"]=true,["Union"]=true}
C.enums["OrientationAlignmentMode"]={["OneAttachment"]=true,["TwoAttachment"]=true}
C.enums["OrthographicMode"]={["Diagonal"]=true,["Horizontal"]=true,["MaxAxis"]=true,["Vertical"]=true}
C.enums["OutfitSource"]={["All"]=true,["Created"]=true,["Purchased"]=true}
C.enums["OutfitType"]={["All"]=true,["Avatar"]=true,["DynamicHead"]=true,["Makeup"]=true,["Shoes"]=true}
C.enums["OutputLayoutMode"]={["Horizontal"]=true,["Vertical"]=true}
C.enums["OverrideMouseIconBehavior"]={["ForceHide"]=true,["ForceShow"]=true,["None"]=true}
C.enums["PackagePermission"]={["Edit"]=true,["NoAccess"]=true,["None"]=true,["Own"]=true,["Revoked"]=true,["UseView"]=true}
C.enums["PageMilestoneType"]={["FunctionallyReady"]=true,["Interactive"]=true,["SurfaceMounted"]=true,["SurfaceReady"]=true}
C.enums["PageType"]={["AvatarEditor"]=true,["AvatarMarketplace"]=true,["ExperienceDetail"]=true,["Party"]=true}
C.enums["PartType"]={["Ball"]=true,["Block"]=true,["Capsule"]=true,["CornerWedge"]=true,["Cylinder"]=true,["Wedge"]=true}
C.enums["ParticleEmitter2DEmissionMode"]={["BoundingBox"]=true,["Point"]=true}
C.enums["ParticleEmitterShape"]={["Box"]=true,["Cylinder"]=true,["Disc"]=true,["Sphere"]=true}
C.enums["ParticleEmitterShapeInOut"]={["InAndOut"]=true,["Inward"]=true,["Outward"]=true}
C.enums["ParticleEmitterShapeStyle"]={["Surface"]=true,["Volume"]=true}
C.enums["ParticleFlipbookLayout"]={["Custom"]=true,["Grid2x2"]=true,["Grid4x4"]=true,["Grid8x8"]=true,["None"]=true}
C.enums["ParticleFlipbookMode"]={["Loop"]=true,["OneShot"]=true,["PingPong"]=true,["Random"]=true}
C.enums["ParticleFlipbookTextureCompatible"]={["Compatible"]=true,["NotCompatible"]=true,["Unknown"]=true}
C.enums["ParticleOrientation"]={["FacingCamera"]=true,["FacingCameraWorldUp"]=true,["VelocityParallel"]=true,["VelocityPerpendicular"]=true}
C.enums["PathStatus"]={["ClosestNoPath"]=true,["ClosestOutOfRange"]=true,["FailFinishNotEmpty"]=true,["FailStartNotEmpty"]=true,["NoPath"]=true,["Success"]=true}
C.enums["PathWaypointAction"]={["Custom"]=true,["Jump"]=true,["Walk"]=true}
C.enums["PathfindingUseImprovedSearch"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["PeoplePageLayout"]={["Card"]=true,["List"]=true}
C.enums["PerformanceOverlayMode"]={["Decals"]=true,["Lights"]=true,["Overdraw"]=true,["Transparent"]=true}
C.enums["PermissionLevelShown"]={["Game"]=true,["Roblox"]=true,["RobloxGame"]=true,["RobloxScript"]=true,["Studio"]=true}
C.enums["PhysicalConstraintType"]={["AnimationConstraint"]=true,["Motor6D"]=true}
C.enums["PhysicsSimulationRate"]={["Fixed120Hz"]=true,["Fixed240Hz"]=true,["Fixed60Hz"]=true}
C.enums["PhysicsSteppingMethod"]={["Adaptive"]=true,["Default"]=true,["Fixed"]=true}
C.enums["PinExperienceStatus"]={["AlreadyExists"]=true,["Failure"]=true,["Success"]=true}
C.enums["PioneerSource"]={["DaveyBazooka"]=true,["Oof"]=true,["Roblox"]=true,["RobloxPioneerTest"]=true}
C.enums["PlaceContentPreference"]={["All"]=true,["MentionsAndReplies"]=true,["None"]=true,["Unknown"]=true}
C.enums["PlacePublishType"]={["None"]=true,["Publish"]=true,["Save"]=true}
C.enums["Platform"]={["Android"]=true,["AndroidTV"]=true,["BeOS"]=true,["Chromecast"]=true,["DOS"]=true,["IOS"]=true,["Linux"]=true,["MetaOS"]=true,["NX"]=true,["None"]=true,["OSX"]=true,["Ouya"]=true,["PS3"]=true,["PS4"]=true,["PS5"]=true,["SteamOS"]=true,["UWP"]=true,["Web"]=true,["WebOS"]=true,["WiiU"]=true,["Windows"]=true,["XBox360"]=true,["XBoxOne"]=true}
C.enums["PlaybackState"]={["Begin"]=true,["Cancelled"]=true,["Completed"]=true,["Delayed"]=true,["Paused"]=true,["Playing"]=true}
C.enums["PlayerActions"]={["CharacterBackward"]=true,["CharacterForward"]=true,["CharacterJump"]=true,["CharacterLeft"]=true,["CharacterRight"]=true}
C.enums["PlayerCharacterDestroyBehavior"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["PlayerChatType"]={["All"]=true,["Team"]=true,["Whisper"]=true}
C.enums["PlayerDeviceTrustDecision"]={["Accept"]=true,["Reject"]=true}
C.enums["PlayerDeviceTrustLevel"]={["Full"]=true,["None"]=true,["Pending"]=true,["Standard"]=true,["Unknown"]=true}
C.enums["PlayerExitReason"]={["CreatorKick"]=true,["PlatformKick"]=true,["Unknown"]=true}
C.enums["PlayerPlatformActivationStatus"]={["Active"]=true,["Lapsed"]=true,["New"]=true,["Reactivated"]=true,["Unknown"]=true}
C.enums["PlayerPlatformSpenderStatus"]={["Active"]=true,["OtherPayer"]=true,["Unknown"]=true}
C.enums["PlayerPresence"]={["Connected"]=true,["Loading"]=true}
C.enums["PluginConnectionTargetType"]={["Edit"]=true,["Test"]=true}
C.enums["PoseEasingDirection"]={["In"]=true,["InOut"]=true,["Out"]=true}
C.enums["PoseEasingStyle"]={["Bounce"]=true,["Constant"]=true,["Cubic"]=true,["CubicV2"]=true,["Elastic"]=true,["Linear"]=true}
C.enums["PositionAlignmentMode"]={["OneAttachment"]=true,["TwoAttachment"]=true}
C.enums["PredictionMode"]={["Automatic"]=true,["Off"]=true,["On"]=true}
C.enums["PredictionStatus"]={["Authoritative"]=true,["None"]=true,["Predicted"]=true}
C.enums["PredictiveStreamingMode"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["PreferredInput"]={["Gamepad"]=true,["KeyboardAndMouse"]=true,["MicroGamepad"]=true,["Touch"]=true}
C.enums["PreferredTextSize"]={["Large"]=true,["Larger"]=true,["Largest"]=true,["Medium"]=true}
C.enums["PrefetchDownloadStatus"]={["Completed"]=true,["Failed"]=true,["InProgress"]=true,["NotStarted"]=true}
C.enums["PrimitiveType"]={["Ball"]=true,["Block"]=true,["CornerWedge"]=true,["Cylinder"]=true,["Null"]=true,["Wedge"]=true}
C.enums["PrivilegeType"]={["Admin"]=true,["Banned"]=true,["Member"]=true,["Owner"]=true,["Visitor"]=true}
C.enums["ProductLocationRestriction"]={["AllGames"]=true,["AllowedGames"]=true,["AvatarShop"]=true}
C.enums["ProductPurchaseChannel"]={["AdReward"]=true,["CommerceProduct"]=true,["ExperienceDetailsPage"]=true,["InExperience"]=true}
C.enums["ProductPurchaseDecision"]={["NotProcessedYet"]=true,["PurchaseGranted"]=true}
C.enums["ProjectionType"]={["Orthographic"]=true,["Perspective"]=true}
C.enums["PromptCreateAssetResult"]={["ModeratedName"]=true,["NoUserInput"]=true,["PermissionDenied"]=true,["PurchaseFailure"]=true,["Success"]=true,["Timeout"]=true,["TokenInvalid"]=true,["UGCValidationFailed"]=true,["UnknownFailure"]=true,["UploadFailed"]=true}
C.enums["PromptCreateAvatarResult"]={["InvalidHumanoidDescription"]=true,["MaxOutfits"]=true,["ModeratedName"]=true,["NoUserInput"]=true,["PermissionDenied"]=true,["PurchaseFailure"]=true,["Success"]=true,["Timeout"]=true,["TokenInvalid"]=true,["UGCValidationFailed"]=true,["UnknownFailure"]=true,["UploadFailed"]=true}
C.enums["PromptCreateOutfitResult"]={["CreationFailure"]=true,["NoUserInput"]=true,["PartialSuccess"]=true,["PermissionDenied"]=true,["Success"]=true,["Timeout"]=true,["UGCValidationFailed"]=true,["UnknownFailure"]=true}
C.enums["PromptCreatePlatformContentResult"]={["ModeratedName"]=true,["NoUserInput"]=true,["PermissionDenied"]=true,["PurchaseFailure"]=true,["Success"]=true,["Timeout"]=true,["TokenInvalid"]=true,["UGCValidationFailed"]=true,["UnknownFailure"]=true,["UploadFailed"]=true}
C.enums["PromptExperienceDetailsResult"]={["PromptClosed"]=true,["TeleportAttempted"]=true}
C.enums["PromptLinkSharingResult"]={["InvalidLaunchData"]=true,["PlayerLeft"]=true,["Success"]=true}
C.enums["PromptPublishAssetResult"]={["NoUserInput"]=true,["PermissionDenied"]=true,["Success"]=true,["Timeout"]=true,["UnknownFailure"]=true,["UploadFailed"]=true}
C.enums["PropertyStatus"]={["Error"]=true,["Ok"]=true,["Warning"]=true}
C.enums["ProximityPromptExclusivity"]={["AlwaysShow"]=true,["OneGlobally"]=true,["OnePerButton"]=true}
C.enums["ProximityPromptInputType"]={["Gamepad"]=true,["Keyboard"]=true,["Touch"]=true}
C.enums["ProximityPromptStyle"]={["Custom"]=true,["Default"]=true}
C.enums["PurchaseOption"]={["Permanent"]=true,["TimedOption"]=true}
C.enums["QualityLevel"]={["Automatic"]=true,["Level01"]=true,["Level02"]=true,["Level03"]=true,["Level04"]=true,["Level05"]=true,["Level06"]=true,["Level07"]=true,["Level08"]=true,["Level09"]=true,["Level10"]=true,["Level11"]=true,["Level12"]=true,["Level13"]=true,["Level14"]=true,["Level15"]=true,["Level16"]=true,["Level17"]=true,["Level18"]=true,["Level19"]=true,["Level20"]=true,["Level21"]=true}
C.enums["QueueDecision"]={["Commit"]=true,["Defer"]=true}
C.enums["R15CollisionType"]={["InnerBox"]=true,["OuterBox"]=true}
C.enums["RaycastFilterType"]={["Exclude"]=true,["Include"]=true}
C.enums["ReadCapturesFromGalleryResult"]={["NeedPermission"]=true,["Success"]=true}
C.enums["ReceiptDecision"]={["NotProcessedYet"]=true,["Processed"]=true}
C.enums["ReceiptType"]={["DeveloperProduct"]=true,["RobuxTransferReceiver"]=true,["RobuxTransferSender"]=true}
C.enums["RecommendationActionType"]={["AddReaction"]=true,["Comment"]=true,["Play"]=true,["Purchase"]=true,["RemoveReaction"]=true,["Report"]=true,["Share"]=true}
C.enums["RecommendationDepartureIntent"]={["Negative"]=true,["Neutral"]=true,["Positive"]=true}
C.enums["RecommendationImpressionType"]={["NotViewable"]=true,["View"]=true}
C.enums["RecommendationItemContentType"]={["Dynamic"]=true,["Interactive"]=true,["Static"]=true}
C.enums["RecommendationItemVisibility"]={["Private"]=true,["Public"]=true}
C.enums["RecommendationPreferenceTargetType"]={["CustomTag"]=true,["Universe"]=true,["User"]=true}
C.enums["RecommendationPreferenceType"]={["AddFollow"]=true,["AddMute"]=true,["RemoveFollow"]=true,["RemoveMute"]=true}
C.enums["RejectCharacterDeletions"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["RenderFidelity"]={["Automatic"]=true,["Performance"]=true,["Precise"]=true}
C.enums["RenderPriority"]={["Camera"]=true,["Character"]=true,["First"]=true,["Input"]=true,["Last"]=true}
C.enums["RenderingCacheOptimizationMode"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["RenderingTestComparisonMethod"]={["diff"]=true,["psnr"]=true}
C.enums["ReplicateInstanceDestroySetting"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["ReplicationMode"]={["Automatic"]=true,["High"]=true,["Low"]=true,["Medium"]=true}
C.enums["ResamplerMode"]={["Default"]=true,["Pixelated"]=true}
C.enums["ReservedHighlightId"]={["Active"]=true,["Hover"]=true,["NegatedPart"]=true,["Selection"]=true,["Standard"]=true}
C.enums["RestPose"]={["Custom"]=true,["Default"]=true,["RotationsReset"]=true}
C.enums["RestPoseModel"]={["FromCustomClip"]=true,["FromRigInACE"]=true,["FromRigInFile"]=true,["FromRigInFileZeroedRotations"]=true}
C.enums["ReturnKeyType"]={["Default"]=true,["Done"]=true,["Go"]=true,["Next"]=true,["Search"]=true,["Send"]=true}
C.enums["ReverbType"]={["Alley"]=true,["Arena"]=true,["Auditorium"]=true,["Bathroom"]=true,["CarpettedHallway"]=true,["Cave"]=true,["City"]=true,["ConcertHall"]=true,["Forest"]=true,["GenericReverb"]=true,["Hallway"]=true,["Hangar"]=true,["LivingRoom"]=true,["Mountains"]=true,["NoReverb"]=true,["PaddedCell"]=true,["ParkingLot"]=true,["Plain"]=true,["Quarry"]=true,["Room"]=true,["SewerPipe"]=true,["StoneCorridor"]=true,["StoneRoom"]=true,["UnderWater"]=true}
C.enums["ReviewableContentState"]={["Completed"]=true,["Failed"]=true,["Pending"]=true}
C.enums["RibbonTool"]={["ColorPicker"]=true,["Group"]=true,["MaterialPicker"]=true,["Move"]=true,["None"]=true,["PivotEditor"]=true,["Rotate"]=true,["Scale"]=true,["Select"]=true,["Transform"]=true,["Ungroup"]=true}
C.enums["RigLabel"]={["Chest"]=true,["HeadBase"]=true,["Index1"]=true,["Index2"]=true,["Index3"]=true,["Invalid"]=true,["LeftAnkle"]=true,["LeftClavicle"]=true,["LeftElbow"]=true,["LeftHip"]=true,["LeftKnee"]=true,["LeftShoulder"]=true,["LeftToeBase"]=true,["LeftWrist"]=true,["Middle1"]=true,["Middle2"]=true,["Middle3"]=true,["Neck"]=true,["Pinky1"]=true,["Pinky2"]=true,["Pinky3"]=true,["RightAnkle"]=true,["RightClavicle"]=true,["RightElbow"]=true,["RightHip"]=true,["RightKnee"]=true,["RightShoulder"]=true,["RightToeBase"]=true,["RightWrist"]=true,["Ring1"]=true,["Ring2"]=true,["Ring3"]=true,["Root"]=true,["Spine"]=true,["Thumb1"]=true,["Thumb2"]=true,["Thumb3"]=true,["Waist"]=true}
C.enums["RigScale"]={["Default"]=true,["Rthro"]=true,["RthroNarrow"]=true}
C.enums["RigType"]={["Custom"]=true,["CustomHumanoid"]=true,["None"]=true,["R15"]=true}
C.enums["RobuxTransferEligibility"]={["Eligible"]=true,["ReceiverNotEligible"]=true,["SenderNotEligible"]=true,["Unknown"]=true}
C.enums["RollOffMode"]={["Inverse"]=true,["InverseTapered"]=true,["Linear"]=true,["LinearSquare"]=true}
C.enums["RolloutState"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["RotationOrder"]={["XYZ"]=true,["XZY"]=true,["YXZ"]=true,["YZX"]=true,["ZXY"]=true,["ZYX"]=true}
C.enums["RotationType"]={["CameraRelative"]=true,["MovementRelative"]=true}
C.enums["RsvpStatus"]={["Going"]=true,["None"]=true,["NotGoing"]=true}
C.enums["RtlTextSupport"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["RunContext"]={["Client"]=true,["Legacy"]=true,["Plugin"]=true,["Server"]=true}
C.enums["RunState"]={["Paused"]=true,["Running"]=true,["Stopped"]=true}
C.enums["RuntimeUndoBehavior"]={["Aggregate"]=true,["Hybrid"]=true,["Snapshot"]=true}
C.enums["SafeAreaCompatibility"]={["FullscreenExtension"]=true,["None"]=true}
C.enums["SalesTypeFilter"]={["All"]=true,["Collectibles"]=true,["Premium"]=true,["TimedOptions"]=true}
C.enums["SandboxedInstanceMode"]={["Default"]=true,["Experimental"]=true}
C.enums["SaveAvatarThumbnailCustomizationFailure"]={["BadDistanceScale"]=true,["BadFieldOfViewDeg"]=true,["BadThumbnailType"]=true,["BadYRotDeg"]=true,["Other"]=true,["Throttled"]=true}
C.enums["SaveFilter"]={["SaveAll"]=true,["SaveGame"]=true,["SaveWorld"]=true}
C.enums["SavedQualitySetting"]={["Automatic"]=true,["QualityLevel1"]=true,["QualityLevel10"]=true,["QualityLevel2"]=true,["QualityLevel3"]=true,["QualityLevel4"]=true,["QualityLevel5"]=true,["QualityLevel6"]=true,["QualityLevel7"]=true,["QualityLevel8"]=true,["QualityLevel9"]=true}
C.enums["ScaleType"]={["Crop"]=true,["Fit"]=true,["Slice"]=true,["Stretch"]=true,["Tile"]=true}
C.enums["ScopeCheckResult"]={["BackendError"]=true,["ConsentAccepted"]=true,["ConsentDenied"]=true,["InvalidArgument"]=true,["InvalidScopes"]=true,["NoUserInput"]=true,["Timeout"]=true,["UnexpectedError"]=true}
C.enums["ScreenInsets"]={["CoreUISafeInsets"]=true,["DeviceSafeInsets"]=true,["None"]=true,["TopbarSafeInsets"]=true}
C.enums["ScreenOrientation"]={["LandscapeLeft"]=true,["LandscapeRight"]=true,["LandscapeSensor"]=true,["Portrait"]=true,["Sensor"]=true}
C.enums["ScreenshotCaptureResult"]={["NoDeviceSupport"]=true,["NoSpaceOnDevice"]=true,["OtherError"]=true,["Success"]=true}
C.enums["ScriptScannerUpdateType"]={["Added"]=true,["Init"]=true,["Removed"]=true}
C.enums["ScriptStoppedReason"]={["Breakpoint"]=true,["Entry"]=true,["Exception"]=true,["Pause"]=true,["Step"]=true}
C.enums["ScriptVariableScope"]={["Global"]=true,["Local"]=true,["Upvalue"]=true}
C.enums["ScrollBarInset"]={["Always"]=true,["None"]=true,["ScrollBar"]=true}
C.enums["ScrollState"]={["Idle"]=true,["Scrolling"]=true}
C.enums["ScrollingDirection"]={["X"]=true,["XY"]=true,["Y"]=true}
C.enums["SecurityCapability"]={["AccessOutsideWrite"]=true,["Animation"]=true,["AssetCreateUpdate"]=true,["AssetManagement"]=true,["AssetRead"]=true,["AssetRequire"]=true,["Assistant"]=true,["Audio"]=true,["Avatar"]=true,["AvatarAppearance"]=true,["AvatarBehavior"]=true,["Basic"]=true,["CSG"]=true,["CapabilityControl"]=true,["Capture"]=true,["Chat"]=true,["Consequences"]=true,["CreateInstances"]=true,["DataStore"]=true,["DynamicGeneration"]=true,["Environment"]=true,["Groups"]=true,["Input"]=true,["InternalTest"]=true,["LegacySound"]=true,["LoadOwnedAsset"]=true,["LoadString"]=true,["LoadUnownedAsset"]=true,["LocalUser"]=true,["Logging"]=true,["Material"]=true,["Monetization"]=true,["Network"]=true,["Physics"]=true,["PlatformAvatarEditing"]=true,["Players"]=true,["Plugin"]=true,["PluginOrOpenCloud"]=true,["PromptExternalPurchase"]=true,["RemoteCommand"]=true,["RemoteEvent"]=true,["RobloxEngine"]=true,["RobloxScript"]=true,["RunClientScript"]=true,["RunServerScript"]=true,["ScriptGlobals"]=true,["SensitiveInput"]=true,["ServerCommunication"]=true,["Social"]=true,["Teleport"]=true,["UI"]=true,["Unassigned"]=true,["WritePlayer"]=true}
C.enums["SelectionBehavior"]={["Escape"]=true,["Stop"]=true}
C.enums["SelectionRenderMode"]={["Both"]=true,["BoundingBoxes"]=true,["Outlines"]=true}
C.enums["SelfViewPosition"]={["BottomLeft"]=true,["BottomRight"]=true,["LastPosition"]=true,["TopLeft"]=true,["TopRight"]=true}
C.enums["SensorMode"]={["ClassicFloor"]=true,["ClassicLadder"]=true,["Floor"]=true,["Ladder"]=true}
C.enums["SensorUpdateType"]={["Manual"]=true,["OnRead"]=true}
C.enums["SerializationFormat"]={["Binary"]=true,["Json"]=true,["Luau"]=true}
C.enums["ServerLiveEditingMode"]={["Disabled"]=true,["Enabled"]=true,["Uninitialized"]=true}
C.enums["ServiceVisibility"]={["Always"]=true,["Off"]=true,["WithChildren"]=true}
C.enums["Severity"]={["Error"]=true,["Hint"]=true,["Information"]=true,["Warning"]=true}
C.enums["ShowAdResult"]={["AdAlreadyShowing"]=true,["AdNotReady"]=true,["InsufficientMemory"]=true,["InternalError"]=true,["ShowCompleted"]=true,["ShowInterrupted"]=true}
C.enums["SignalBehavior"]={["AncestryDeferred"]=true,["Default"]=true,["Deferred"]=true,["Immediate"]=true}
C.enums["SimulationMode"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["SizeConstraint"]={["RelativeXX"]=true,["RelativeXY"]=true,["RelativeYY"]=true}
C.enums["SlimTintMode"]={["ContentId"]=true,["DataModelState"]=true,["LevelOfDetail"]=true,["MeshResourcePtr"]=true,["Meshes"]=true,["None"]=true,["TranscoderStatus"]=true}
C.enums["SlimTranscoderStatus"]={["Failed"]=true,["Succeeded"]=true,["Transcoding"]=true,["Unknown"]=true}
C.enums["SlimViewContext"]={["Editor"]=true,["ImGui"]=true,["Player"]=true}
C.enums["SolverConvergenceMetricType"]={["AlgorithmAgnostic"]=true,["IterationBased"]=true}
C.enums["SolverConvergenceVisualizationMode"]={["Disabled"]=true,["PerEdge"]=true,["PerIsland"]=true}
C.enums["SortDirection"]={["Ascending"]=true,["Descending"]=true}
C.enums["SortOrder"]={["Custom"]=true,["LayoutOrder"]=true,["Name"]=true}
C.enums["SpecialKey"]={["ChatHotkey"]=true,["End"]=true,["Home"]=true,["Insert"]=true,["PageDown"]=true,["PageUp"]=true}
C.enums["StartCorner"]={["BottomLeft"]=true,["BottomRight"]=true,["TopLeft"]=true,["TopRight"]=true}
C.enums["StateObjectFieldType"]={["Boolean"]=true,["CFrame"]=true,["Color3"]=true,["Float"]=true,["INVALID"]=true,["Instance"]=true,["Random"]=true,["Vector2"]=true,["Vector3"]=true}
C.enums["StateReferenceFrame"]={["CurrentState"]=true,["LastObservedState"]=true,["PreviousState"]=true}
C.enums["Status"]={["Confusion"]=true,["Poison"]=true}
C.enums["StepFrequency"]={["Hz1"]=true,["Hz10"]=true,["Hz15"]=true,["Hz30"]=true,["Hz5"]=true,["Hz60"]=true}
C.enums["StreamOutBehavior"]={["Default"]=true,["LowMemory"]=true,["Opportunistic"]=true}
C.enums["StreamingIntegrityMode"]={["Default"]=true,["Disabled"]=true,["MinimumRadiusPause"]=true,["PauseOutsideLoadedArea"]=true}
C.enums["StreamingPauseMode"]={["ClientPhysicsPause"]=true,["Default"]=true,["Disabled"]=true}
C.enums["StrokeSizingMode"]={["FixedSize"]=true,["ScaledSize"]=true}
C.enums["StudioAction"]={["ClearSelection"]=true,["Copy"]=true,["Cut"]=true,["DeleteSelected"]=true,["DuplicateSelection"]=true,["Paste"]=true,["Redo"]=true,["SelectAll"]=true,["Undo"]=true,["ZoomExtents"]=true}
C.enums["StudioCaptureBufferStatus"]={["Error"]=true,["NotStarted"]=true,["Pending"]=true,["Ready"]=true}
C.enums["StudioCaptureScreenshotFormat"]={["PNG"]=true,["RGBA8"]=true}
C.enums["StudioCloseMode"]={["CloseDoc"]=true,["CloseStudio"]=true,["LogOut"]=true,["None"]=true}
C.enums["StudioDataModelType"]={["Edit"]=true,["None"]=true,["PlayClient"]=true,["PlayServer"]=true,["Standalone"]=true}
C.enums["StudioPlaceUpdateFailureReason"]={["Other"]=true,["TeamCreateConflict"]=true}
C.enums["StudioScriptEditorColorCategories"]={["AICOOverlayButtonBackground"]=true,["AICOOverlayButtonBackgroundHover"]=true,["AICOOverlayButtonBackgroundPressed"]=true,["AICOOverlayText"]=true,["ActiveLine"]=true,["Background"]=true,["Bool"]=true,["Bracket"]=true,["Builtin"]=true,["Comment"]=true,["DebuggerCurrentLine"]=true,["DebuggerErrorLine"]=true,["Default"]=true,["DocViewCodeBackground"]=true,["Error"]=true,["FindSelectionBackground"]=true,["Function"]=true,["FunctionName"]=true,["Hint"]=true,["IndentationRuler"]=true,["Info"]=true,["Keyword"]=true,["Local"]=true,["LuauKeyword"]=true,["MatchingWordBackground"]=true,["MenuBackground"]=true,["MenuBorder"]=true,["MenuPrimaryText"]=true,["MenuScrollbarBackground"]=true,["MenuScrollbarHandle"]=true,["MenuSecondaryText"]=true,["MenuSelectedBackground"]=true,["MenuSelectedText"]=true,["Method"]=true,["Nil"]=true,["Number"]=true,["Operator"]=true,["Property"]=true,["ReviewableChangeAddedText"]=true,["ReviewableChangeRemovedText"]=true,["Ruler"]=true,["SelectionBackground"]=true,["SelectionText"]=true,["Self"]=true,["String"]=true,["TODO"]=true,["Type"]=true,["Warning"]=true,["Whitespace"]=true}
C.enums["StudioScriptEditorColorPresets"]={["Custom"]=true,["Extra1"]=true,["Extra2"]=true,["RobloxDefault"]=true}
C.enums["StudioStyleGuideColor"]={["AICOOverlayButtonBackground"]=true,["AICOOverlayButtonBackgroundHover"]=true,["AICOOverlayButtonBackgroundPressed"]=true,["AICOOverlayText"]=true,["AttributeCog"]=true,["Border"]=true,["BreakpointMarker"]=true,["BrightText"]=true,["Button"]=true,["ButtonBorder"]=true,["ButtonText"]=true,["CategoryItem"]=true,["ChatIncomingBgColor"]=true,["ChatIncomingTextColor"]=true,["ChatModeratedMessageColor"]=true,["ChatOutgoingBgColor"]=true,["ChatOutgoingTextColor"]=true,["CheckedFieldBackground"]=true,["CheckedFieldBorder"]=true,["CheckedFieldIndicator"]=true,["ColorPickerFrame"]=true,["CurrentMarker"]=true,["Dark"]=true,["DebuggerCurrentLine"]=true,["DebuggerErrorLine"]=true,["DialogButton"]=true,["DialogButtonBorder"]=true,["DialogButtonText"]=true,["DialogMainButton"]=true,["DialogMainButtonText"]=true,["DiffFilePathBackground"]=true,["DiffFilePathBorder"]=true,["DiffFilePathText"]=true,["DiffLineNum"]=true,["DiffLineNumAdditionBackground"]=true,["DiffLineNumDeletionBackground"]=true,["DiffLineNumHover"]=true,["DiffLineNumNoChangeBackground"]=true,["DiffLineNumSeparatorBackground"]=true,["DiffLineNumSeparatorBackgroundHover"]=true,["DiffTextAddition"]=true,["DiffTextAdditionBackground"]=true,["DiffTextDeletion"]=true,["DiffTextDeletionBackground"]=true,["DiffTextHunkInfo"]=true,["DiffTextNoChange"]=true,["DiffTextNoChangeBackground"]=true,["DiffTextSeparatorBackground"]=true,["DimmedText"]=true,["DocViewCodeBackground"]=true,["DropShadow"]=true,["Dropdown"]=true,["EmulatorBar"]=true,["EmulatorDropDown"]=true,["ErrorText"]=true,["FilterButtonAccent"]=true,["FilterButtonBorder"]=true,["FilterButtonBorderAlt"]=true,["FilterButtonChecked"]=true,["FilterButtonDefault"]=true,["FilterButtonHover"]=true,["GameSettingsTableItem"]=true,["GameSettingsTooltip"]=true,["HeaderSection"]=true,["InfoBarWarningBackground"]=true,["InfoBarWarningText"]=true,["InfoText"]=true,["InputFieldBackground"]=true,["InputFieldBorder"]=true,["Item"]=true,["Light"]=true,["LinkText"]=true,["MainBackground"]=true,["MainButton"]=true,["MainText"]=true,["Mid"]=true,["Midlight"]=true,["Notification"]=true,["OnboardingCover"]=true,["OnboardingHighlight"]=true,["OnboardingShadow"]=true,["RibbonButton"]=true,["RibbonTab"]=true,["RibbonTabTopBar"]=true,["ScriptBackground"]=true,["ScriptBool"]=true,["ScriptBracket"]=true,["ScriptBuiltInFunction"]=true,["ScriptComment"]=true,["ScriptEditorCurrentLine"]=true,["ScriptError"]=true,["ScriptFindSelectionBackground"]=true,["ScriptFunction"]=true,["ScriptFunctionName"]=true,["ScriptHint"]=true,["ScriptInformation"]=true,["ScriptKeyword"]=true,["ScriptLocal"]=true,["ScriptLuauKeyword"]=true,["ScriptMatchingWordSelectionBackground"]=true,["ScriptMethod"]=true,["ScriptNil"]=true,["ScriptNumber"]=true,["ScriptOperator"]=true,["ScriptProperty"]=true,["ScriptRuler"]=true,["ScriptSelectionBackground"]=true,["ScriptSelectionText"]=true,["ScriptSelf"]=true,["ScriptSideWidget"]=true,["ScriptString"]=true,["ScriptText"]=true,["ScriptTodo"]=true,["ScriptWarning"]=true,["ScriptWhitespace"]=true,["ScrollBar"]=true,["ScrollBarBackground"]=true,["SensitiveText"]=true,["Separator"]=true,["Shadow"]=true,["StatusBar"]=true,["SubText"]=true,["Tab"]=true,["TabBar"]=true,["TableItem"]=true,["Titlebar"]=true,["TitlebarText"]=true,["Tooltip"]=true,["ViewPortBackground"]=true,["WarningText"]=true}
C.enums["StudioStyleGuideModifier"]={["Default"]=true,["Disabled"]=true,["Hover"]=true,["Pressed"]=true,["Selected"]=true}
C.enums["Style"]={["AlternatingSupports"]=true,["BridgeStyleSupports"]=true,["NoSupports"]=true}
C.enums["SubscriptionExpirationReason"]={["Lapsed"]=true,["ProductDeleted"]=true,["ProductInactive"]=true,["SubscriberCancelled"]=true,["SubscriberRefunded"]=true}
C.enums["SubscriptionPaymentStatus"]={["Paid"]=true,["Refunded"]=true}
C.enums["SubscriptionPeriod"]={["Month"]=true}
C.enums["SubscriptionState"]={["Expired"]=true,["NeverSubscribed"]=true,["SubscribedRenewalPaymentPending"]=true,["SubscribedWillNotRenew"]=true,["SubscribedWillRenew"]=true}
C.enums["SurfaceConstraint"]={["Hinge"]=true,["Motor"]=true,["None"]=true,["SteppingMotor"]=true}
C.enums["SurfaceGuiShape"]={["CurvedHorizontally"]=true,["Flat"]=true}
C.enums["SurfaceGuiSizingMode"]={["FixedSize"]=true,["PixelsPerStud"]=true}
C.enums["SurfaceType"]={["Glue"]=true,["Hinge"]=true,["Inlet"]=true,["Motor"]=true,["Smooth"]=true,["SmoothNoOutlines"]=true,["SteppingMotor"]=true,["Studs"]=true,["Universal"]=true,["Weld"]=true}
C.enums["SwipeDirection"]={["Down"]=true,["Left"]=true,["None"]=true,["Right"]=true,["Up"]=true}
C.enums["SystemThemeValue"]={["dark"]=true,["error"]=true,["light"]=true,["systemDark"]=true,["systemLight"]=true}
C.enums["TableMajorAxis"]={["ColumnMajor"]=true,["RowMajor"]=true}
C.enums["TeamCreateErrorState"]={["NoError"]=true,["PlaceSizeApproachingLimit"]=true,["PlaceSizeTooLarge"]=true,["PlaceUploadFailing"]=true}
C.enums["Technology"]={["Compatibility"]=true,["Future"]=true,["Legacy"]=true,["ShadowMap"]=true,["Unified"]=true,["Voxel"]=true}
C.enums["TelemetryBackend"]={["Counter"]=true,["EphemeralCounter"]=true,["EphemeralStat"]=true,["EventIngest"]=true,["Points"]=true,["Stat"]=true,["Teletune"]=true,["UNSPECIFIED"]=true}
C.enums["TelemetryStandardizedField"]={["AddArchitectureInfo"]=true,["AddCpuInfo"]=true,["AddCurrentContextName"]=true,["AddDatacenterId"]=true,["AddMemoryInfo"]=true,["AddOsInfo"]=true,["AddPlaceId"]=true,["AddPlaceInstanceId"]=true,["AddPlaySessionId"]=true,["AddSessionInfo"]=true,["AddUniverseId"]=true}
C.enums["TeleportMethod"]={["Teleport"]=true,["TeleportPartyAsync"]=true,["TeleportSwitchServer"]=true,["TeleportToInstanceBack"]=true,["TeleportToPlaceInstance"]=true,["TeleportToPrivateServer"]=true,["TeleportToSpawnByName"]=true,["TeleportToVIPServer"]=true,["TeleportUnknown"]=true}
C.enums["TeleportResult"]={["Failure"]=true,["Flooded"]=true,["GameEnded"]=true,["GameFull"]=true,["GameNotFound"]=true,["IsTeleporting"]=true,["Success"]=true,["Unauthorized"]=true}
C.enums["TeleportState"]={["Failed"]=true,["InProgress"]=true,["RequestedFromServer"]=true,["Started"]=true,["WaitingForServer"]=true}
C.enums["TeleportType"]={["ToInstance"]=true,["ToInstanceBack"]=true,["ToPlace"]=true,["ToReservedServer"]=true,["ToVIPServer"]=true}
C.enums["TerrainAcquisitionMethod"]={["Convert"]=true,["EditAddTool"]=true,["EditReplaceTool"]=true,["EditSeaLevelTool"]=true,["Generate"]=true,["Import"]=true,["Legacy"]=true,["None"]=true,["Other"]=true,["RegionFillTool"]=true,["RegionPasteTool"]=true,["Template"]=true}
C.enums["TerrainFace"]={["Bottom"]=true,["Side"]=true,["Top"]=true}
C.enums["TerrainLiquidMergeOperation"]={["Difference"]=true,["Intersect"]=true,["None"]=true,["Source"]=true,["Union"]=true}
C.enums["TerrainSolidMergeOperation"]={["Cut"]=true,["Difference"]=true,["Dig"]=true,["Intersect"]=true,["None"]=true,["Paint"]=true,["Place"]=true,["Source"]=true,["Union"]=true}
C.enums["TestCaseStatus"]={["Fail"]=true,["Pass"]=true,["Skipped"]=true,["TimedOut"]=true}
C.enums["TestRunStatus"]={["Fail"]=true,["NoTests"]=true,["Pass"]=true,["Skipped"]=true}
C.enums["TextChannelDisplayMode"]={["AllTextChannels"]=true,["DefaultTextChannels"]=true}
C.enums["TextChatCommandMatchMode"]={["Exact"]=true,["StartsWith"]=true,["WholeWord"]=true}
C.enums["TextChatMessageStatus"]={["Floodchecked"]=true,["InvalidPrivacySettings"]=true,["InvalidTextChannelPermissions"]=true,["MessageTooLong"]=true,["ModerationTimeout"]=true,["Sending"]=true,["Success"]=true,["TextFilterFailed"]=true,["Unknown"]=true}
C.enums["TextDirection"]={["Auto"]=true,["LeftToRight"]=true,["RightToLeft"]=true}
C.enums["TextFilterContext"]={["PrivateChat"]=true,["PublicChat"]=true}
C.enums["TextInputType"]={["Default"]=true,["Email"]=true,["NewPassword"]=true,["NewPasswordShown"]=true,["NoSuggestions"]=true,["Number"]=true,["OneTimePassword"]=true,["Password"]=true,["PasswordShown"]=true,["Phone"]=true,["Username"]=true}
C.enums["TextTruncate"]={["AtEnd"]=true,["None"]=true,["SplitWord"]=true}
C.enums["TextXAlignment"]={["Center"]=true,["Left"]=true,["Right"]=true}
C.enums["TextYAlignment"]={["Bottom"]=true,["Center"]=true,["Top"]=true}
C.enums["TextureMode"]={["Static"]=true,["Stretch"]=true,["Wrap"]=true}
C.enums["TextureQueryType"]={["Humanoid"]=true,["HumanoidOrphaned"]=true,["NonHumanoid"]=true,["NonHumanoidOrphaned"]=true}
C.enums["ThreadPoolConfig"]={["Auto"]=true,["PerCore1"]=true,["PerCore2"]=true,["PerCore3"]=true,["PerCore4"]=true,["Threads1"]=true,["Threads16"]=true,["Threads2"]=true,["Threads3"]=true,["Threads4"]=true,["Threads8"]=true}
C.enums["ThrottlingPriority"]={["Default"]=true,["ElevatedOnServer"]=true,["Extreme"]=true}
C.enums["ThumbnailSize"]={["Size100x100"]=true,["Size150x150"]=true,["Size180x180"]=true,["Size352x352"]=true,["Size420x420"]=true,["Size48x48"]=true,["Size60x60"]=true}
C.enums["ThumbnailType"]={["AvatarBust"]=true,["AvatarThumbnail"]=true,["HeadShot"]=true}
C.enums["TickCountSampleMethod"]={["Benchmark"]=true,["Fast"]=true,["Precise"]=true}
C.enums["TitleBarControlsPosition"]={["Left"]=true,["Right"]=true,["Unknown"]=true}
C.enums["TitleBarMode"]={["Custom"]=true,["Native"]=true}
C.enums["TonemapperPreset"]={["Default"]=true,["Retro"]=true}
C.enums["TopBottom"]={["Bottom"]=true,["Center"]=true,["Top"]=true}
C.enums["TouchCameraMovementMode"]={["Classic"]=true,["Default"]=true,["Follow"]=true,["Orbital"]=true}
C.enums["TouchMovementMode"]={["ClickToMove"]=true,["DPad"]=true,["Default"]=true,["DynamicThumbstick"]=true,["Thumbpad"]=true,["Thumbstick"]=true}
C.enums["TrackerError"]={["AudioError"]=true,["AudioNoPermission"]=true,["InitFailed"]=true,["NoAudio"]=true,["NoService"]=true,["NoVideo"]=true,["Ok"]=true,["UnsupportedDevice"]=true,["VideoError"]=true,["VideoNoPermission"]=true,["VideoUnsupported"]=true}
C.enums["TrackerExtrapolationFlagMode"]={["Auto"]=true,["ExtrapolateFacsAndPose"]=true,["ExtrapolateFacsOnly"]=true,["ForceDisabled"]=true}
C.enums["TrackerFaceTrackingStatus"]={["FaceTrackingHasTrackingError"]=true,["FaceTrackingIsOccluded"]=true,["FaceTrackingLost"]=true,["FaceTrackingNoFaceFound"]=true,["FaceTrackingSuccess"]=true,["FaceTrackingUninitialized"]=true,["FaceTrackingUnknown"]=true}
C.enums["TrackerLodFlagMode"]={["Auto"]=true,["ForceFalse"]=true,["ForceTrue"]=true}
C.enums["TrackerLodValueMode"]={["Auto"]=true,["Force0"]=true,["Force1"]=true}
C.enums["TrackerMode"]={["Audio"]=true,["AudioVideo"]=true,["None"]=true,["Video"]=true}
C.enums["TrackerPromptEvent"]={["LODCameraRecommendDisable"]=true}
C.enums["TrackerType"]={["Face"]=true,["None"]=true,["UpperBody"]=true}
C.enums["TriStateBoolean"]={["False"]=true,["True"]=true,["Unknown"]=true}
C.enums["TweenStatus"]={["Canceled"]=true,["Completed"]=true}
C.enums["UIBlurStrength"]={["Heavy"]=true,["Light"]=true,["Medium"]=true}
C.enums["UICaptureMode"]={["All"]=true,["None"]=true}
C.enums["UIDragDetectorBoundingBehavior"]={["Automatic"]=true,["EntireObject"]=true,["HitPoint"]=true}
C.enums["UIDragDetectorDragRelativity"]={["Absolute"]=true,["Relative"]=true}
C.enums["UIDragDetectorDragSpace"]={["LayerCollector"]=true,["Parent"]=true,["Reference"]=true}
C.enums["UIDragDetectorDragStyle"]={["Rotate"]=true,["Scriptable"]=true,["TranslateLine"]=true,["TranslatePlane"]=true}
C.enums["UIDragDetectorResponseStyle"]={["CustomOffset"]=true,["CustomScale"]=true,["Offset"]=true,["Scale"]=true}
C.enums["UIDragSpeedAxisMapping"]={["XX"]=true,["XY"]=true,["YY"]=true}
C.enums["UIFlexAlignment"]={["Fill"]=true,["None"]=true,["SpaceAround"]=true,["SpaceBetween"]=true,["SpaceEvenly"]=true}
C.enums["UIFlexMode"]={["Custom"]=true,["Fill"]=true,["Grow"]=true,["None"]=true,["Shrink"]=true}
C.enums["UIInteractionMode"]={["AllowUserChoice"]=true,["FocusSelection"]=true,["VirtualCursor"]=true}
C.enums["UITheme"]={["Dark"]=true,["Light"]=true}
C.enums["UiMessageType"]={["UiMessageError"]=true,["UiMessageInfo"]=true}
C.enums["UpdateState"]={["UpdateAvailable"]=true,["UpdateFailed"]=true,["UpdateInProgress"]=true,["UpdateNotAvailable"]=true,["UpdateReady"]=true}
C.enums["UploadCaptureResult"]={["CaptureModerated"]=true,["CaptureNotInGallery"]=true,["IneligibleCapture"]=true,["NeedPermission"]=true,["Success"]=true,["UploadFailed"]=true,["UploadPending"]=true,["UploadQuotaReached"]=true}
C.enums["UsageContext"]={["Default"]=true,["Preview"]=true}
C.enums["UserAcquisitionSource"]={["Ads"]=true,["ContinueToPlay"]=true,["Curation"]=true,["Friends"]=true,["HomeOther"]=true,["HomeRecommendation"]=true,["Other"]=true,["PendingAttribution"]=true,["Search"]=true,["Teleport"]=true,["Unknown"]=true}
C.enums["UserCFrame"]={["Floor"]=true,["Head"]=true,["LeftHand"]=true,["RightHand"]=true}
C.enums["UserIdMode"]={["Domain"]=true,["Global"]=true,["Invalid"]=true}
C.enums["UserInputState"]={["Begin"]=true,["Cancel"]=true,["Change"]=true,["End"]=true,["None"]=true}
C.enums["UserInputType"]={["Accelerometer"]=true,["Focus"]=true,["Gamepad1"]=true,["Gamepad2"]=true,["Gamepad3"]=true,["Gamepad4"]=true,["Gamepad5"]=true,["Gamepad6"]=true,["Gamepad7"]=true,["Gamepad8"]=true,["Gyro"]=true,["InputMethod"]=true,["Keyboard"]=true,["MouseButton1"]=true,["MouseButton2"]=true,["MouseButton3"]=true,["MouseMovement"]=true,["MouseWheel"]=true,["None"]=true,["TextInput"]=true,["Touch"]=true}
C.enums["UserNewReturningStatus"]={["New"]=true,["Returning"]=true,["Unknown"]=true}
C.enums["UserReturnStatus"]={["New"]=true,["Returning"]=true,["Unknown"]=true}
C.enums["VRComfortSetting"]={["Comfort"]=true,["Custom"]=true,["Expert"]=true,["Normal"]=true}
C.enums["VRControllerModelMode"]={["Disabled"]=true,["Transparent"]=true}
C.enums["VRDeviceType"]={["HTCVive"]=true,["OculusQuest"]=true,["OculusRift"]=true,["Unknown"]=true,["ValveIndex"]=true}
C.enums["VRLaserPointerMode"]={["Disabled"]=true,["DualPointer"]=true,["Pointer"]=true}
C.enums["VRPresentationMode"]={["Flat"]=true,["Stereo"]=true}
C.enums["VRSafetyBubbleMode"]={["Anyone"]=true,["NoOne"]=true,["OnlyFriends"]=true}
C.enums["VRScaling"]={["Off"]=true,["World"]=true}
C.enums["VRSessionState"]={["Focused"]=true,["Idle"]=true,["Stopping"]=true,["Undefined"]=true,["Visible"]=true}
C.enums["VRTouchpad"]={["Left"]=true,["Right"]=true}
C.enums["VRTouchpadMode"]={["ABXY"]=true,["Touch"]=true,["VirtualThumbstick"]=true}
C.enums["VelocityConstraintMode"]={["Line"]=true,["Plane"]=true,["Vector"]=true}
C.enums["VerifiedLevel"]={["High"]=true,["Low"]=true}
C.enums["VerticalAlignment"]={["Bottom"]=true,["Center"]=true,["Top"]=true}
C.enums["VerticalScrollBarPosition"]={["Left"]=true,["Right"]=true}
C.enums["VibrationMotor"]={["Large"]=true,["LeftHand"]=true,["LeftTrigger"]=true,["RightHand"]=true,["RightTrigger"]=true,["Small"]=true}
C.enums["VideoCaptureResult"]={["OtherError"]=true,["ScreenSizeChanged"]=true,["Success"]=true,["TimeLimitReached"]=true}
C.enums["VideoCaptureStartedResult"]={["CapturingAlready"]=true,["NoDeviceSupport"]=true,["NoSpaceOnDevice"]=true,["OtherError"]=true,["Success"]=true}
C.enums["VideoDeviceCaptureQuality"]={["Default"]=true,["High"]=true,["Low"]=true,["Medium"]=true}
C.enums["VideoError"]={["AllocFailed"]=true,["BadParameter"]=true,["CodecCloseFailed"]=true,["CodecInitFailed"]=true,["CreateFailed"]=true,["DecodeFailed"]=true,["DownloadFailed"]=true,["EAgain"]=true,["EncodeFailed"]=true,["Eof"]=true,["Generic"]=true,["NoPermission"]=true,["NoService"]=true,["Ok"]=true,["ParsingFailed"]=true,["ReleaseFailed"]=true,["StreamNotFound"]=true,["Unknown"]=true,["Unsupported"]=true}
C.enums["VideoSampleSize"]={["Full"]=true,["Large"]=true,["Medium"]=true,["Small"]=true}
C.enums["ViewMode"]={["Decal"]=true,["GeometryComplexity"]=true,["None"]=true,["Transparent"]=true}
C.enums["VirtualCursorMode"]={["Default"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["VirtualFileAccessMode"]={["Read"]=true,["ReadWrite"]=true}
C.enums["VirtualInputMode"]={["None"]=true,["Playing"]=true,["Recording"]=true}
C.enums["VoiceChatDistanceAttenuationType"]={["Inverse"]=true,["Legacy"]=true}
C.enums["VoiceChatState"]={["Ended"]=true,["Failed"]=true,["Idle"]=true,["Joined"]=true,["Joining"]=true,["JoiningRetry"]=true,["Leaving"]=true}
C.enums["VoiceClientLeaveReasons"]={["ClientNetworkDisconnected"]=true,["ClientShutdown"]=true,["ImguiDebugLeave"]=true,["LuaInitiated"]=true,["PlayerLeft"]=true,["PublishFailed"]=true,["RejoinReceived"]=true,["Unknown"]=true,["VoiceReboot"]=true}
C.enums["VoiceControlPath"]={["Join"]=true,["Publish"]=true,["Subscribe"]=true}
C.enums["VoiceRccReconnectReason"]={["BlockListChanged"]=true,["CloseRoom"]=true,["FAEUpdate"]=true,["Migration"]=true,["Unknown"]=true}
C.enums["VolumetricAudio"]={["Automatic"]=true,["Disabled"]=true,["Enabled"]=true}
C.enums["WaterDirection"]={["NegX"]=true,["NegY"]=true,["NegZ"]=true,["X"]=true,["Y"]=true,["Z"]=true}
C.enums["WaterForce"]={["Max"]=true,["Medium"]=true,["None"]=true,["Small"]=true,["Strong"]=true}
C.enums["WebSocketState"]={["Closed"]=true,["Closing"]=true,["Connecting"]=true,["Open"]=true}
C.enums["WebStreamClientState"]={["Closed"]=true,["Connecting"]=true,["Error"]=true,["Open"]=true}
C.enums["WebStreamClientType"]={["RawStream"]=true,["SSE"]=true,["WebSocket"]=true}
C.enums["WeldConstraintPreserve"]={["All"]=true,["None"]=true,["Touching"]=true}
C.enums["WhenUserFirstPlayed"]={["Days0To30"]=true,["Days181To365"]=true,["Days31To90"]=true,["Days366Plus"]=true,["Days91To180"]=true,["Unknown"]=true}
C.enums["WhisperChatPrivacyMode"]={["AllUsers"]=true,["NoOne"]=true}
C.enums["WindSoundProfile"]={["Foliage"]=true,["Turbulence"]=true,["Whistle"]=true}
C.enums["WindowFullscreenMethod"]={["InGameMenu"]=true,["KeyboardShortcut"]=true,["OsWindowControl"]=true,["Programmatic"]=true,["TitleBar"]=true}
C.enums["WindowState"]={["Maximized"]=true,["Minimized"]=true,["Normal"]=true}
C.enums["WrapLayerAutoSkin"]={["Disabled"]=true,["EnabledOverride"]=true,["EnabledPreserve"]=true}
C.enums["WrapLayerDebugMode"]={["BoundCage"]=true,["BoundCageAndLinks"]=true,["HSRInner"]=true,["HSRInnerReverse"]=true,["HSROuter"]=true,["HSROuterDetail"]=true,["LayerCage"]=true,["LayerCageFittedToBase"]=true,["LayerCageFittedToPrev"]=true,["None"]=true,["OuterCage"]=true,["PreWrapDeformerOuterCage"]=true,["Rbf"]=true,["Reference"]=true,["ReferenceMeshAfterMorph"]=true,["SkinningTransfer"]=true}
C.enums["WrapTargetDebugMode"]={["None"]=true,["OuterCageDetail"]=true,["PreWrapDeformerCage"]=true,["Rbf"]=true,["TargetCageCompressed"]=true,["TargetCageInterface"]=true,["TargetCageOriginal"]=true,["TargetLayerCageCompressed"]=true,["TargetLayerCageOriginal"]=true,["TargetLayerInterface"]=true}
C.enums["ZIndexBehavior"]={["Global"]=true,["Sibling"]=true}
C.globals["DebuggerManager"]=true
C.globals["Delay"]=true
C.globals["ElapsedTime"]=true
C.globals["Enum"]=true
C.globals["PluginManager"]=true
C.globals["Stats"]=true
C.globals["UserSettings"]=true
C.globals["Version"]=true
C.globals["Wait"]=true
C.globals["collectgarbage"]=true
C.globals["delay"]=true
C.globals["elapsedTime"]=true
C.globals["game"]=true
C.globals["loadstring"]=true
C.globals["plugin"]=true
C.globals["script"]=true
C.globals["settings"]=true
C.globals["shared"]=true
C.globals["spawn"]=true
C.globals["stats"]=true
C.globals["tick"]=true
C.globals["time"]=true
C.globals["wait"]=true
C.globals["warn"]=true
C.globals["workspace"]=true
C.counts={types=1016,members=5295,libraries=51,libraryMembers=245,globals=25,enums=670,enumItems=3823}
return C

end)()
local ApiInference = (function()
-- Static metadata lookup only; no API calls or privileged runtime access.
local A={counts=ApiCatalog.counts}
function A.typeNames() local names={} for n in pairs(ApiCatalog.types) do names[#names+1]=n end; table.sort(names); return names end
function A.enumItem(enum,item) return ApiCatalog.enums[enum] and ApiCatalog.enums[enum][item] or false end
function A.member(class,name)
    for _=1,64 do
        local rec=ApiCatalog.types[class]; if not rec then return nil end
        local m=rec.members[name]; if m then return m end
        class=rec.parent
    end
end
local function literal(e) return e and e.kind=='literal' and Rules.literal(e.token) end
local function global(e) return e and e.kind=='ref' and not e.binding and e.name end
local function className(n) return n and ApiCatalog.types[n] and n or nil end
function A.new(model,step)
    local init,cache,active={},{},{}
    for i,a in ipairs(model.assignments) do
        if step then step('API context',i,#model.assignments) end
        local b=a.left.binding
        if b and b.writes==1 and a.right then init[b.id]=a.right end
    end
    local infer
    infer=function(e,depth)
        depth=depth or 0; if not e or depth>24 then return nil end
        if e.kind=='group' then return infer(e.arg,depth+1) end
        if e.kind=='ref' then
            if not e.binding then if e.name=='workspace' then return 'Workspace' elseif e.name=='game' then return 'DataModel' end; return nil end
            local id=e.binding.id; if e.binding.annotation and className(e.binding.annotation) then return e.binding.annotation end; if cache[id]~=nil then return cache[id] or nil end
            if active[id] then return nil end; active[id]=true
            local v=infer(init[id],depth+1); active[id]=nil; cache[id]=v or false; return v
        elseif e.kind=='call' then
            local b=e.base
            if e.method then
                if e.method=='GetService' and global(b)=='game' then return className(literal(e.args[1])) end
                if e.method=='FindFirstChildOfClass' or e.method=='FindFirstChildWhichIsA' then return className(literal(e.args[1])) end
                local c=infer(b,depth+1); if not c then return nil end
                local m=A.member(c,e.method); return m and m:sub(1,2)=='m:' and className(m:sub(3)) or nil
            elseif b.kind=='member' then
                local g=global(b.base)
                if g=='Instance' and b.name=='new' then return className(literal(e.args[1])) end
                if b.name=='new' and ApiCatalog.libraries[g] and ApiCatalog.libraries[g].new then return className(g) end
            end
        elseif e.kind=='member' then
            local c=infer(e.base,depth+1); if not c then return nil end
            local m=A.member(c,e.name); return m and m:sub(1,2)=='p:' and className(m:sub(3)) or nil
        end
    end
    return infer
end
return A

end)()
local EvidenceGraph = (function()
-- Scores are deterministic evidence weights, not calibrated probabilities.
local G={}
local function binding(e) return e and e.kind=='ref' and e.binding and e.binding.id>0 and e.binding or nil end
local function global(e) return e and e.kind=='ref' and not e.binding and e.name or nil end
local function path(e,depth)
    depth=depth or 0; if not e or depth>32 then return nil end
    if e.kind=='ref' then return global(e) end
    if e.kind=='member' then local b=path(e.base,depth+1); return b and b..'.'..e.name end
end
local function signature(e) return e and e.kind=='call' and (e.method or path(e.base)) or nil end
local function lit(e) return e and e.kind=='literal' and Rules.literal(e.token) or nil end
local function offer(b,name,weight,reason)
    if not b or not name or not Rules.generic(b.name) then return end
    name=Rules.clean(name); if not name or #name>64 or Rules.generic(name) then return end
    b.evidence=b.evidence or {}; local rec=b.evidence[name] or {weight=0,reasons={}}; b.evidence[name]=rec
    if not rec.reasons[reason] then rec.reasons[reason]=weight; rec.weight=rec.weight+weight end
end
local function rank(b)
    local a={}; for n,r in pairs(b.evidence or {}) do a[#a+1]={name=n,weight=r.weight,reasons=r.reasons} end
    table.sort(a,function(x,y) return x.weight==y.weight and x.name<y.name or x.weight>y.weight end); return a
end
local function guess(e,slot)
    if not e then return nil end
    if e.kind=='group' then if not slot or slot==1 then return guess(e.arg,1) end; return nil end
    if e.kind=='call' then
        local p=signature(e); local pack=Roles.resultPacks[p]; if pack and pack[slot or 1] then return pack[slot or 1],90,'return role '..p end
        if slot and slot>1 then return nil end
        if e.method then
            if e.method=='GetService' and global(e.base)=='game' then return lit(e.args[1]),98,'service literal' end
            if e.method=='WaitForChild' or e.method=='FindFirstChild' or e.method=='FindFirstChildOfClass' or e.method=='FindFirstChildWhichIsA' then return lit(e.args[1]),100,'child/class literal' end
            if e.method=='GetAttribute' then return lit(e.args[1]),87,'attribute literal' end
            if Knowledge.methods[e.method] then return Knowledge.methods[e.method],85,'method result '..e.method end
        elseif p=='Instance.new' then return lit(e.args[1]),98,'instance class'
        elseif p=='require' then local a=e.args[1]; if a and a.kind=='member' then return a.name..'Module',88,'module member' end
        elseif p=='string.split' and e.args[2] and e.args[2].kind=='literal' and (e.args[2].token.value=='"\\n"' or e.args[2].token.value=="'\\n'") then return 'lines',98,'newline split'
        elseif Roles.constructors[p] then return Roles.constructors[p],90,'constructor '..p
        elseif Knowledge.calls[p] then return Knowledge.calls[p],85,'call result '..p
        elseif e.base.kind=='member' then
            local lib=global(e.base.base); local m=e.base.name
            if lib and m=='new' and Knowledge.constructors[lib] then return Knowledge.constructors[lib],90,'constructor '..lib end
            if lib and Knowledge.libraries[lib] and Knowledge.libraries[lib][m] then return Knowledge.libraries[lib][m],85,'library result '..p end
        end
    elseif e.kind=='member' then
        if path(e)=='script.Parent' then return 'scriptParent',96,'script parent' end
        if path(e)=='workspace.CurrentCamera' then return 'camera',98,'current camera' end
        if Roles.constructors[path(e)] then return Roles.constructors[path(e)],85,'known member' end
        return Roles.memberValues[e.name] or e.name,82,'member value '..e.name
    elseif e.kind=='unary' and e.op=='#' then return 'itemCount',82,'length result'
    elseif e.kind=='table' then return 'items',30,'table literal'
    elseif e.kind=='literal' then
        if e.token.kind=='number' then return 'numberValue',20,'numeric literal' end
        if e.token.kind=='string' then return 'textValue',25,'string literal' end
        if e.token.value=='true' or e.token.value=='false' then return 'enabled',25,'boolean literal' end
    elseif e.kind=='choice' then
        local name,weight
        for _,c in ipairs(e.choices) do local n,w=guess(c); if not n or (name and name~=n) then return nil end; name=n; weight=math.min(weight or w,w) end
        return name,weight,'conditional consensus'
    end
end
function G.collect(model,step,hints)
    for _,h in ipairs(hints or {}) do offer(model.bindings[h.id],h.name,65,h.reason) end
    local infer=ApiInference.new(model,step)
    local links,fnBindings={},{}
    for _,b in ipairs(model.bindings) do
        -- Exact same-line function metadata, never a general comment replacement.
        if b.role=='function' and Rules.generic(b.name) and model.source then
            local finish=model.source:find('\n',b.token.last+1,true) or (#model.source+1)
            local tail=model.source:sub(b.token.last+1,finish-1)
            local declared=tail:match('^%s*%([^()]*%)%s*%-%-%s*name:%s*([%a_][%w_]*)%s*$')
            if declared then offer(b,declared,98,'explicit function name metadata') end
        end
        if b.annotation and ApiCatalog.types[b.annotation] then
            local n=Roles.typeRoles[b.annotation] or b.annotation
            -- A type is useful evidence, not a guarantee of semantic role.
            offer(b,n,45,'declared type '..b.annotation)
        end
    end
    for i,a in ipairs(model.assignments) do
        if step then step('Assignment evidence',i,#model.assignments) end
        local b,r=binding(a.left),a.right
        if b then
            local n,w,why=guess(r or (a.pack and a.first),a.pack and a.slot or 1); if not n and r then local class=infer(r); if class then n,w,why=class,82,'catalog result type '..class end end; offer(b,n,w,why)
            local other=binding(r)
            if other and other~=b then links[#links+1]={b,other}
            elseif r and r.kind=='ref' and not other and not Rules.generic(r.name) then offer(b,r.name,45,'alias of named value')
            elseif r and r.kind=='function' then fnBindings[b.id]=r end
        elseif a.left.kind=='member' and r then
            offer(binding(r),Roles.memberValues[a.left.name] or a.left.name,95,'assigned to property '..a.left.name)
            offer(binding(a.left.base),Knowledge.members[a.left.name],76,'property receiver '..a.left.name)
        end
    end
    -- A local function that writes one well-known property gets a reviewable role hint.
    local properties={}
    for _,a in ipairs(model.assignments) do
        if a.owner>0 and a.left.kind=='member' and Roles.memberValues[a.left.name] then
            local p=properties[a.owner] or {}; properties[a.owner]=p; p[a.left.name]=true
        end
    end
    for id,f in pairs(fnBindings) do
        local p=properties[f.id]; if p then local name,count=nil,0; for n in pairs(p) do name=n; count=count+1 end
            if count==1 then offer(model.bindings[id],'update'..name,65,'function writes property '..name) end
        end
    end
    for i,m in ipairs(model.members) do if step then step('Member evidence',i,#model.members) end; offer(binding(m.base),Knowledge.members[m.name],76,'member usage '..m.name) end
    for _,loop in ipairs(model.loops) do
        if loop.mode=='numeric' then offer(loop.bindings[1],'index',86,'numeric iterator')
        else
            local sig=signature(loop.values[1]); if sig=='pairs' or sig=='ipairs' then
                offer(loop.bindings[1],sig=='ipairs' and 'index' or 'key',88,'iterator key'); offer(loop.bindings[2],'item',88,'iterator value')
            end
        end
    end
    for i,c in ipairs(model.calls) do
        if step then step('Call evidence',i,#model.calls) end
        local sig=signature(c); local roles=c.method and Roles.methodArguments[c.method] or Roles.arguments[sig]
        if roles then for i,n in ipairs(roles) do offer(binding(c.args[i]),n,84,'argument '..sig..' #'..i) end end
        if c.method=='Connect' and c.base.kind=='member' then
            local f=c.args[1]; local names=Roles.events[c.base.name]; if f and f.kind=='function' and names then for i,n in ipairs(names) do offer(f.params[i],n,95,'event '..c.base.name..' #'..i) end end
        end
        local target=binding(c.base); local f=not c.method and target and fnBindings[target.id]
        if f and target.writes==1 then
            for i,p in ipairs(f.params) do local arg=c.args[i]; local other=binding(arg)
                if other then links[#links+1]={p,other} else local n,w=guess(arg); if n and w>=80 then offer(p,n,65,'call argument evidence') end end
            end
        end
    end
    -- Direct local-call return summaries; no assumptions about arbitrary dynamic dispatch.
    local byFunction={}
    for _,ret in ipairs(model.returns or {}) do
        local list=byFunction[ret.owner] or {}; byFunction[ret.owner]=list; list[#list+1]=ret.values
    end
    for i,a in ipairs(model.assignments) do
        if step then step('Local return evidence',i,#model.assignments) end
        local dest=binding(a.left); local call=a.right or (a.pack and a.first)
        if dest and call and call.kind=='call' and not call.method then
            local target=binding(call.base); local fn=target and target.writes==1 and fnBindings[target.id]
            local rets=fn and byFunction[fn.id]; local slot=a.pack and a.slot or 1
            if rets and #rets>0 then
                local consensus,valid=nil,true
                for _,values in ipairs(rets) do
                    local value=values[slot]; local n,w=guess(value)
                    if not n and value then local b=binding(value); local top=b and rank(b)[1]; if top then n,w=top.name,top.weight end end
                    if not n or not w or w<80 or (consensus and consensus~=n) then valid=false; break end
                    consensus=n
                end
                if valid then offer(dest,consensus,70,'local function return consensus') end
            end
        end
    end
    -- Bounded propagation across single-write aliases; never infer a runtime type.
    for pass=1,4 do
        local pending={}
        for i,pair in ipairs(links) do
            if step then step('Alias pass '..pass,i,#links) end
            local dest,src=pair[1],pair[2]
            if dest.writes<=1 and src.writes<=1 then
                local ranked=rank(src); local first=ranked[1]; if first and first.weight>=80 and (not ranked[2] or first.weight-ranked[2].weight>=20) then
                    pending[#pending+1]={dest,first.name,72,'alias evidence from binding '..src.id}
                elseif not Rules.generic(src.name) then pending[#pending+1]={dest,src.name,72,'named alias from binding '..src.id} end
            end
        end
        for _,p in ipairs(pending) do offer(p[1],p[2],p[3],p[4]) end
    end
    return rank
end
return G

end)()
local RewriteVerifier = (function()
local V={}
function V.render(source,model,items,step)
    local changes={}
    for i,item in ipairs(items) do if step then step('Plan edits',i,#items) end; if item.safe then
        local b=model.bindings[item.bindingId]; for _,tok in ipairs(b.refs) do changes[#changes+1]={first=tok.first,last=tok.last,text=item.new} end
    end end
    table.sort(changes,function(a,b) return a.first<b.first end)
    local out,last={},1
    for i,c in ipairs(changes) do if step then step('Merge edits',i,#changes) end; if c.first<last then error('Overlapping edits') end; out[#out+1]=source:sub(last,c.first-1); out[#out+1]=c.text; last=c.last+1 end
    out[#out+1]=source:sub(last); return table.concat(out),#changes
end
function V.verify(before,after,items,step)
    if #before.tokens~=#after.tokens or #before.bindings~=#after.bindings then return false,'Token or binding count changed' end
    local names={}; for _,item in ipairs(items) do if item.safe then names[item.bindingId]=item.new end end
    for i,x in ipairs(before.tokens) do
        if step then step('Verify references',i,#before.tokens) end
        local y=after.tokens[i]; local a,b=before.refs[x.first],after.refs[y.first]
        if a~=b or x.kind~=y.kind then return false,'Reference graph changed at token '..i end
        local expected=names[a] or x.value
        if y.value~=expected then return false,'Unexpected edit at token '..i end
    end
    return true
end
return V

end)()
local Feedback = (function()
-- Explicitly reviewed naming preferences. No source execution, network, or silent auto-training.
local F={}
function F.new() return {rules={},count=0} end
function F.restore(raw)
    local profile=F.new()
    if type(raw)~='table' or type(raw.rules)~='table' then return profile end
    local keys={}; for k in pairs(raw.rules) do if type(k)=='string' and #k<=4096 then keys[#keys+1]=k end end; table.sort(keys)
    for _,k in ipairs(keys) do
        local n=raw.rules[k]
        if type(n)=='string' and #n<=64 and n:match('^[%a_][%w_]*$') and not Tokenizer.keywords[n] and not Rules.generic(n) then
            profile.rules[k]=n; profile.count=profile.count+1
            if profile.count>=128 then break end
        end
    end
    return profile
end
local function key(role,name,reason) return role.."|"..name.."|"..reason end
function F.teach(profile,item,corrected)
    if type(profile)~='table' or type(profile.rules)~='table' or type(item)~='table' then return false,'Invalid profile or suggestion' end
    if type(corrected)~='string' or #corrected>64 or not corrected:match('^[%a_][%w_]*$') or Tokenizer.keywords[corrected] or Rules.generic(corrected) then return false,'Use a meaningful valid identifier' end
    local top=item.alternatives and item.alternatives[1]
    if not top or type(top.reasons)~='table' then return false,'No evidence to learn from' end
    local evidence={}; for r,w in pairs(top.reasons) do if w>=80 then evidence[#evidence+1]=r end end; table.sort(evidence)
    if #evidence==0 then return false,'No strong contextual evidence' end
    if type(item.role)~='string' or type(top.name)~='string' then return false,'Invalid evidence identity' end
    local k=key(item.role,top.name,table.concat(evidence,';'))
    if #k>4096 then return false,'Evidence key too large' end
    if profile.rules[k] and profile.rules[k]~=corrected then return false,'Conflicting preference; reset profile to change it' end
    if not profile.rules[k] then if profile.count>=128 then return false,'Profile full' end; profile.count=profile.count+1 end
    profile.rules[k]=corrected; return true,'Preference learned for matching evidence; review only'
end
function F.suggest(profile,b,best)
    if type(profile)~='table' or type(profile.rules)~='table' then return nil end
    local evidence={}; for r,w in pairs(best.reasons) do if w>=80 then evidence[#evidence+1]=r end end; table.sort(evidence)
    local n=profile.rules[key(b.role,best.name,table.concat(evidence,';'))]
    if type(n)=='string' and #n<=64 and n:match('^[%a_][%w_]*$') and not Tokenizer.keywords[n] and not Rules.generic(n) then return n end
end
return F

end)()
local ProjectGraph = (function()
-- Project-local static summaries. Only explicit source text and import maps; never executes require().
local P={}
local function path(e,depth)
    depth=depth or 0
    if not e or depth>64 then return nil end
    if e.kind=='ref' and not e.binding then return e.name end
    if e.kind=='member' then local p=path(e.base,depth+1); return p and p..'.'..e.name end
    if e.kind=='literal' and e.token.kind=='string' then return e.token.value:match('^"([%w_./%-]+)"$') or e.token.value:match("^'([%w_./%-]+)'$") end
end
local function isRequire(e) return e and e.kind=='call' and not e.method and e.base.kind=='ref' and not e.base.binding and e.base.name=='require' end
local function resultName(e)
    if not e then return nil end
    if e.kind=='member' then return Roles.memberValues[e.name] or Rules.clean(e.name) end
    if e.kind=='call' and e.base.kind=='member' and path(e.base.base)=='Instance' and e.base.name=='new' then return Rules.literal(e.args[1] and e.args[1].token) end
    if e.kind=='ref' and not Rules.generic(e.name) then return e.name end
end
function P.inspect(model,imports)
    local dependencies,aliases,exports={}, {},{}
    for _,a in ipairs(model.assignments) do
        local b=a.left.binding; local e=a.right
        if b and b.writes==1 and isRequire(e) then
            local p=path(e.args[1]); local target=p and imports[p]
            if target then aliases[b.id]=target; dependencies[target]=true end
        end
    end
    local returned,ambiguous=nil,false
    for _,r in ipairs(model.returns) do
        if r.owner==0 then
            local e=r.values[1]; local b=e and e.kind=='ref' and e.binding
            if not b or (returned and returned~=b) then ambiguous=true else returned=b end
        end
    end
    if returned and not ambiguous and returned.writes==1 then
        local byFn={}
        for _,r in ipairs(model.returns) do local l=byFn[r.owner] or {}; byFn[r.owner]=l; l[#l+1]=r.values end
        local seen={}
        for _,a in ipairs(model.assignments) do
            local l,r=a.left,a.right
            if l.kind=='member' and l.base.binding==returned then
                if seen[l.name] then exports[l.name]=nil
                elseif r and r.kind=='function' then
                    local names=byFn[r.id] or {}; local n,valid=nil,#names>0
                    for _,v in ipairs(names) do local name=resultName(v[1]); if not name or (n and n~=name) then valid=false; break end; n=name end
                    if valid then exports[l.name]=n end
                elseif r then exports[l.name]=resultName(r) end
                seen[l.name]=true
            end
        end
    end
    return {dependencies=dependencies,aliases=aliases,exports=exports}
end
function P.hints(model,info,summaries)
    local out={}
    for _,a in ipairs(model.assignments) do
        local dest=a.left.binding; local e=a.right
        if dest and e then
            local receiver,member
            if e.kind=='member' then receiver,member=e.base,e.name
            elseif e.kind=='call' then
                if e.method then receiver,member=e.base,e.method
                elseif e.base.kind=='member' then receiver,member=e.base.base,e.base.name end
            end
            local b=receiver and receiver.binding; local target=b and info.aliases[b.id]; local summary=target and summaries[target]
            local n=summary and summary.exports[member]
            if n then out[#out+1]={id=dest.id,name=n,reason='project export '..target..'.'..member} end
        end
    end
    return out
end
return P

end)()
local Analyzer = (function()
-- SIRE: Semantic Identifier Recovery Engine. Source-only, offline.
local A={lex=Tokenizer.lex,apiCounts=ApiInference.counts,apiMember=ApiInference.member,apiTypeNames=ApiInference.typeNames,apiEnumItem=ApiInference.enumItem}
local function failure(source,reason) return {items={},source=source,output=source,canApply=false,reason=reason,tokenCount=0,editCount=0,verified=false} end
local function analyze(source,profile,options)
    assert(type(source)=='string','Expected source text')
    local large=type(options)=='table' and options.large==true
    local giant=type(options)=='table' and options.giant==true
    local sourceLimit,tokenLimit=giant and 1000000 or (large and 160000 or 100000),giant and 250000 or (large and 48000 or 24000)
    local step=type(options)=='table' and options.step or nil
    if #source>sourceLimit then return failure(source,'Source budget exceeded: '..sourceLimit..' bytes') end
    local ok,model=pcall(ScopeParser.parse,source,tokenLimit,step)
    if not ok then return failure(source,'Unsupported or invalid syntax: '..tostring(model)) end
    local rank=EvidenceGraph.collect(model,step,options and options.projectHints)
    local items,occupied,suffix={},model.occupied,{}
    local function unique(name)
        if not occupied[name] then occupied[name]=true; return name end
        local k=suffix[name] or 2; while occupied[name..k] do k=k+1 end; suffix[name]=k+1; occupied[name..k]=true; return name..k
    end
    for i,b in ipairs(model.bindings) do
        if step then step('Rank names',i,#model.bindings) end
        if Rules.generic(b.name) then
            local ranked=rank(b); local best,second=ranked[1],ranked[2]
            if best then
                local reasons={}; for r in pairs(best.reasons) do reasons[#reasons+1]=r end; table.sort(reasons)
                local preferred=Feedback.suggest(profile,b,best)
                local safe=not preferred and best.weight>=80 and (not second or best.weight-second.weight>=20)
                -- Conflicting strong evidence is review-only regardless of accumulated points.
                if second and second.weight>=80 then safe=false end
                items[#items+1]={bindingId=b.id,old=b.name,new=unique(preferred or best.name),baseName=best.name,learned=preferred~=nil,line=b.token.line,score=math.min(99,best.weight),reason=table.concat(reasons,'; ')..(preferred and '; reviewed preference (manual only)' or ''),safe=safe,uses=#b.refs,captured=b.captured,role=b.role,alternatives=ranked}
            end
        end
    end
    local output,count=RewriteVerifier.render(source,model,items,step)
    if #output>sourceLimit then return failure(source,'Renamed output exceeds source budget; split source or use large mode') end
    local parsed,after=pcall(ScopeParser.parse,output,tokenLimit,step)
    local verified,why=false,'Reparse failed'; if parsed then verified,why=RewriteVerifier.verify(model,after,items,step) end
    if not verified then for _,item in ipairs(items) do item.safe=false end; output=source; count=0 end
    return {items=items,source=source,output=output,canApply=verified and count>0,reason=verified and ('Reference graph verified; '..count..' token edits. Review inferred meanings.') or tostring(why),tokenCount=#model.tokens,verified=verified,bindingCount=#model.bindings,scopeCount=#model.scopes,editCount=count}
end
function A.analyze(source,profile,options)
    assert(type(source)=='string','Expected source text')
    local ok,result=pcall(analyze,source,profile,options)
    if not ok then return failure(source,'Analysis aborted safely: '..tostring(result)) end
    return result
end
-- Exact input chunks, in order, no line trimming. Global graph protects cross-batch bindings.
function A.analyzeChunks(chunks,profile,options)
    assert(type(chunks)=='table','Expected ordered source chunks')
    local size=0
    for i,chunk in ipairs(chunks) do
        assert(type(chunk)=='string','Expected string chunk #'..i)
        size=size+#chunk
        if size>1000000 then return {items={},canApply=false,verified=false,reason='Chunk input budget exceeded; original chunks retained by caller'} end
    end
    local opts={giant=true,step=options and options.step}
    local r=A.analyze(table.concat(chunks),profile,opts); r.inputChunks=#chunks; return r
end
function A.start(source,profile,options)
    local budget=math.max(64,math.min(8192,options and options.batchSize or 512))
    local count,phase,last=0,nil,0
    local co=coroutine.create(function()
        local opts={large=options and options.large,giant=options and options.giant,step=function(p,i,total)
            count=count+1
            if p~=phase or i<last or count>=budget then
                phase,last,count=p,i,0; coroutine.yield({phase=p,processed=i,total=total})
            else last=i end
        end}
        return A.analyze(source,profile,opts)
    end)
    local job={done=false}
    function job:cancel() self.done=true; self.result=failure(source,'Analysis cancelled'); co=nil end
    function job:step()
        if self.done then return nil,self.result end
        local ok,value=coroutine.resume(co)
        if not ok then self.done=true; self.result=failure(source,tostring(value)); co=nil; return nil,self.result end
        if coroutine.status(co)=='dead' then self.done=true; self.result=value; co=nil; return nil,value end
        return value,nil
    end
    return job
end
-- Analyze supplied files independently with shared, review-only static export summaries.
function A.analyzeProject(files,profile)
    assert(type(files)=='table','Expected array of source files')
    local summaries,models,results,seen={}, {}, {},{}
    local bytes=0
    assert(#files<=128,'Project file budget exceeded')
    for i,file in ipairs(files) do
        assert(type(file.id)=='string' and #file.id<=256 and not seen[file.id],'Unique file id required')
        assert(type(file.source)=='string','Expected source text'); seen[file.id]=true; bytes=bytes+#file.source
        assert(bytes<=4000000,'Project byte budget exceeded')
        local ok,model=false,nil
        if #file.source<=1000000 then ok,model=pcall(ScopeParser.parse,file.source,250000) end
        if ok then
            models[i]=model; summaries[file.id]=ProjectGraph.inspect(model,file.imports or {})
        end
    end
    for i,file in ipairs(files) do
        local info=summaries[file.id]; local hints=info and ProjectGraph.hints(models[i],info,summaries) or {}
        results[i]={id=file.id,analysis=A.analyze(file.source,profile,{giant=true,projectHints=hints}),dependencies=info and info.dependencies or {},exports=info and info.exports or {}}
        models[i]=nil
    end
    return results
end
-- Explicit approval of a single suggestion; reparse and verify before exposing a preview.
function A.review(source,id,name,options)
    if type(name)~='string' or #name>64 or not name:match('^[%a_][%w_]*$') or Tokenizer.keywords[name] then return failure(source,'Invalid identifier') end
    local limit=options and options.giant and 250000 or (options and options.large and 48000 or 24000)
    local byteLimit=options and options.giant and 1000000 or (options and options.large and 160000 or 100000)
    if #source>byteLimit then return failure(source,'Source budget exceeded') end
    local ok,r=pcall(function()
        local model=ScopeParser.parse(source,limit); local b=model.bindings[id]
        if not b or not Rules.generic(b.name) or model.occupied[name] then return failure(source,'Unknown binding or identifier collision') end
        local items={{bindingId=id,new=name,safe=true}}
        local output,count=RewriteVerifier.render(source,model,items)
        if #output>byteLimit then return failure(source,'Output budget exceeded') end
        local after=ScopeParser.parse(output,limit); local verified,reason=RewriteVerifier.verify(model,after,items)
        if not verified then return failure(source,reason) end
        return {source=source,output=output,verified=true,canApply=true,editCount=count,items={},reason='Explicit reviewed rename verified'}
    end)
    return ok and r or failure(source,'Review failed safely: '..tostring(r))
end
A.newProfile=Feedback.new
A.teach=Feedback.teach
A.restoreProfile=Feedback.restore
function A.preview(result) return result.output or result.source end
return A

end)()

return Analyzer
end
local automaticNames = (function()
-- Pure text post-processing. No script handles, bytecode, execution or network.
local AutomaticNames = {}
function AutomaticNames.run(source, analyzer, pause, current)
    if type(source) ~= 'string' or #source == 0 then return source, 'Empty source', 0 end
    if #source > 1000000 then return source, 'Source exceeds analysis budget', 0 end
    local job = analyzer.start(source, nil, {large=true,giant=#source>160000,batchSize=2048})
    while not job.done do
        if current and not current() then job:cancel(); return source,'Cancelled',0 end
        local _, result = job:step()
        if result then
            if result.verified and result.canApply and type(result.output)=='string' then
                return result.output, 'Verified names', result.editCount or 0
            end
            return source, result.reason or 'No verified changes', 0
        end
        if pause then pause() end
    end
    return source, 'No verified changes', 0
end
return AutomaticNames

end)()
local function analyzeDisplaySource(source,pause,current)
 if not cachedAnalyzer then cachedAnalyzer=loadSIREAnalyzer() end
 return automaticNames.run(source,cachedAnalyzer,pause,current)
end
local CopyBatches = (function()
-- Exact ranges into the existing Notepad text, never a second source buffer.
local Batches = {}
Batches.MAX_BYTES = 12000
Batches.MAX_LINES = 200
local function continuation(byte)
    return byte and byte >= 128 and byte < 192
end
function Batches.plan(source, byteLimit, lineLimit)
    assert(type(source) == 'string', 'Expected source text')
    byteLimit = math.max(4, math.floor(byteLimit or Batches.MAX_BYTES))
    lineLimit = math.max(1, math.floor(lineLimit or Batches.MAX_LINES))
    local ranges, start, line = {}, 1, 1
    while start <= #source do
        local ceiling = math.min(#source, start + byteLimit - 1)
        local segment = string.sub(source,start,ceiling)
        local lastNewline, count, cursor = nil, 0, 1
        while cursor <= #segment do
            local n = string.find(segment, '\n', cursor, true)
            if not n then break end
            lastNewline, count, cursor = start+n-1, count + 1, n + 1
            if count >= lineLimit then break end
        end
        local finish = ceiling
        if count >= lineLimit or (ceiling < #source and lastNewline) then
            finish = lastNewline
        elseif ceiling < #source then
            while finish >= start and continuation(string.byte(source, finish + 1)) do finish -= 1 end
            if finish>start and string.byte(source,finish)==13 and string.byte(source,finish+1)==10 then finish-=1 end
            if finish < start then finish = ceiling end -- malformed input fallback
        end
        local endsWithNewline = string.byte(source, finish) == 10
        local endLine = line + count - (endsWithNewline and 1 or 0)
        ranges[#ranges+1] = {first=start, last=finish, firstLine=line, lastLine=endLine,
            continued=start > 1 and string.byte(source,start-1) ~= 10,
            splitLine=finish < #source and not endsWithNewline}
        start, line = finish + 1, line + count
    end
    return ranges
end
function Batches.part(source, range)
    return string.sub(source, range.first, range.last)
end
return Batches

end)()
local CopyTabs = (function()
-- Inline pagination for the existing Copy action. No new source access.
local CopyTabs = {}
function CopyTabs.attach(parent, copyButton, codeFrame, copyText, Main)
    local row = Instance.new('ScrollingFrame', parent)
    row.Name = 'CopyParts'; row.Position = UDim2.new(0,0,1,-88); row.Size = UDim2.new(1,0,0,36)
    row.BackgroundColor3 = Color3.fromRGB(32,40,52); row.BorderSizePixel = 0
    row.ScrollBarThickness = 5; row.ScrollingDirection = Enum.ScrollingDirection.X
    row.CanvasSize = UDim2.new(); row.AutomaticCanvasSize = Enum.AutomaticSize.X; row.Visible = false
    local layout = Instance.new('UIListLayout',row); layout.FillDirection = Enum.FillDirection.Horizontal
    layout.Padding = UDim.new(0,4); layout.SortOrder = Enum.SortOrder.LayoutOrder
    local snapshot, ranges, selected = nil, {}, 0
    local function tr(key) return Main.UIText and Main.UIText(key) or key end
    local function setVisible(show)
        row.Visible = show
        codeFrame.Frame.Size = UDim2.new(1,0,1,show and -120 or -84)
    end
    local function clear()
        for _,obj in ipairs(row:GetChildren()) do if obj:IsA('TextButton') then obj:Destroy() end end
        snapshot, ranges, selected = nil, {}, 0
        copyButton.Text=tr('Copy to Clipboard')
        setVisible(false)
    end
    local function write(text)
        local ok, err = pcall(copyText,text)
        if not ok then warn('[DeX] Copy failed: '..tostring(err)) end
        return ok
    end
    local show
    show = function(source, copySmall)
        clear()
        snapshot, ranges = source, CopyBatches.plan(source)
        if #ranges <= 1 then
            if copySmall then
                if write(source) then copyButton.Text=tr('Copied') else copyButton.Text=tr('Copy failed') end
            end
            return
        end
        setVisible(true)
        copyButton.Text=tr('Copy parts')..' ('..#ranges..')'
        row.CanvasPosition = Vector2.new(0,0)
        for i,range in ipairs(ranges) do
            local button=Instance.new('TextButton',row)
            button.Name='CopyPart'..i; button.LayoutOrder=i; button.Size=UDim2.new(0,145,1,-6)
            button.BackgroundColor3=Color3.fromRGB(45,58,76); button.BorderSizePixel=0
            button.TextColor3=Color3.fromRGB(231,240,252); button.Font=Enum.Font.SourceSans
            button.TextSize=14; button.TextWrapped=true
            local function label()
                return tr('Part')..' '..i..'/'..#ranges..' • '..tr('Lines')..' '..range.firstLine..'–'..range.lastLine..((range.continued or range.splitLine) and ' *' or '')
            end
            button.Text=label()
            button.Activated:Connect(function()
                local current=codeFrame:GetText()
                if current~=snapshot then
                    show(current,false)
                    return
                end
                if write(CopyBatches.part(snapshot,range)) then
                    selected=i
                    for _,b in ipairs(row:GetChildren()) do
                        if b:IsA('TextButton') then b.BackgroundColor3=Color3.fromRGB(45,58,76) end
                    end
                    button.BackgroundColor3=Color3.fromRGB(37,110,88)
                    copyButton.Text=tr('Copied part')..' '..selected..'/'..#ranges
                else copyButton.Text=tr('Copy failed') end
            end)
        end
    end
    copyButton.Activated:Connect(function() show(codeFrame:GetText(),true) end)
    return {prepare=function() show(codeFrame:GetText(),false) end, reset=function() clear(); if Main.BindUIText then Main.BindUIText(copyButton,'Copy to Clipboard') else copyButton.Text='Copy to Clipboard' end end,
        refreshLanguage=function()
            if row.Visible then
                for i,r in ipairs(ranges) do
                    local b=row:FindFirstChild('CopyPart'..i)
                    if b then b.Text=tr('Part')..' '..i..'/'..#ranges..' • '..tr('Lines')..' '..r.firstLine..'–'..r.lastLine..((r.continued or r.splitLine) and ' *' or '') end
                end
                copyButton.Text=selected>0 and (tr('Copied part')..' '..selected..'/'..#ranges) or (tr('Copy parts')..' ('..#ranges..')')
            end
        end}
end
return CopyTabs

end)()


local function main()
	local ScriptViewer = {}
	local window, codeFrame
	local sourceGeneration = 0
	local statusLabel
	local copyTabs
	
	local execute, clear, dumpbtn
	
	local PreviousScr = nil
	
	ScriptViewer.DumpFunctions = function(scr)
		-- thanks King.Kevin#6025 you'll obviously be credited (no discord tag since that can easily be impersonated)
		local getgc = getgc or get_gc_objects
		local getupvalues = (debug and debug.getupvalues) or getupvalues or getupvals
		local getconstants = (debug and debug.getconstants) or getconstants or getconsts
		local getinfo = (debug and (debug.getinfo or debug.info)) or getinfo
		local original = ("\n-- // Function Dumper made by King.Kevin\n-- // Script Path: %s\n\n--[["):format(getPath(scr))
		local dump = original
		local functions, function_count, data_base = {}, 0, {}
		function functions:add_to_dump(str, indentation, new_line)
			local new_line = new_line or true
			dump = dump .. ("%s%s%s"):format(string.rep("		", indentation), tostring(str), new_line and "\n" or "")
		end
		function functions:get_function_name(func)
			local n = getinfo(func).name
			return n ~= "" and n or "Unknown Name"
		end
		function functions:dump_table(input, indent, index)
			local indent = indent < 0 and 0 or indent
			functions:add_to_dump(("%s [%s] %s"):format(tostring(index), tostring(typeof(input)), tostring(input)), indent - 1)
			local count = 0
			for index, value in pairs(input) do
				count = count + 1
				if type(value) == "function" then
					functions:add_to_dump(("%d [function] = %s"):format(count, functions:get_function_name(value)), indent)
				elseif type(value) == "table" then
					if not data_base[value] then
						data_base[value] = true
						functions:add_to_dump(("%d [table]:"):format(count), indent)
						functions:dump_table(value, indent + 1, index)
					else
						functions:add_to_dump(("%d [table] (Recursive table detected)"):format(count), indent)
					end
				else
					functions:add_to_dump(("%d [%s] = %s"):format(count, tostring(typeof(value)), tostring(value)), indent)
				end
			end
		end
		function functions:dump_function(input, indent)
			functions:add_to_dump(("\nFunction Dump: %s"):format(functions:get_function_name(input)), indent)
			functions:add_to_dump(("\nFunction Upvalues: %s"):format(functions:get_function_name(input)), indent)
			for index, upvalue in pairs(getupvalues(input)) do
				if type(upvalue) == "function" then
					functions:add_to_dump(("%d [function] = %s"):format(index, functions:get_function_name(upvalue)), indent + 1)
				elseif type(upvalue) == "table" then
					if not data_base[upvalue] then
						data_base[upvalue] = true
						functions:add_to_dump(("%d [table]:"):format(index), indent + 1)
						functions:dump_table(upvalue, indent + 2, index)
					else
						functions:add_to_dump(("%d [table] (Recursive table detected)"):format(index), indent + 1)
					end
				else
					functions:add_to_dump(("%d [%s] = %s"):format(index, tostring(typeof(upvalue)), tostring(upvalue)), indent + 1)
				end
			end
			functions:add_to_dump(("\nFunction Constants: %s"):format(functions:get_function_name(input)), indent)
			for index, constant in pairs(getconstants(input)) do
				if type(constant) == "function" then
					functions:add_to_dump(("%d [function] = %s"):format(index, functions:get_function_name(constant)), indent + 1)
				elseif type(constant) == "table" then
					if not data_base[constant] then
						data_base[constant] = true
						functions:add_to_dump(("%d [table]:"):format(index), indent + 1)
						functions:dump_table(constant, indent + 2, index)
					else
						functions:add_to_dump(("%d [table] (Recursive table detected)"):format(index), indent + 1)
					end
				else
					functions:add_to_dump(("%d [%s] = %s"):format(index, tostring(typeof(constant)), tostring(constant)), indent + 1)
				end
			end
		end
		for _, _function in pairs(env.getgc()) do
			if typeof(_function) == "function" and getfenv(_function).script and getfenv(_function).script == scr then
				functions:dump_function(_function, 0)
				functions:add_to_dump("\n" .. ("="):rep(100), 0, false)
			end
		end
		local source = codeFrame:GetText()

		if dump ~= original then source = source .. dump .. "]]" end
		codeFrame:SetText(source)
		
		window:Show()
	end

	ScriptViewer.Init = function()
		window = Lib.Window.new()
		window:SetTitle("Notepad")
		local view = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800,600)
		local mobile = service.UserInputService.TouchEnabled
		window:Resize(mobile and math.min(650, math.floor(view.X * .86)) or 600, mobile and math.min(440, math.floor(view.Y * .72)) or 440)
		ScriptViewer.Window = window

		codeFrame = Lib.CodeFrame.new()
		codeFrame.Frame.Position = UDim2.new(0,0,0,32)
		codeFrame.Frame.Size = UDim2.new(1,0,1,-84)
		codeFrame.Frame.Parent = window.GuiElems.Content
		
		local copy = Instance.new("TextButton",window.GuiElems.Content)
		copy.BackgroundTransparency = 1
		copy.TextScaled = false
		copy.TextSize = 14
		copy.Font = Enum.Font.GothamMedium
		copy.AutoButtonColor = false
		copy.Size = UDim2.new(0.33,0,0,32)
		copy.Position = UDim2.new(0,0,0,0)
		Main.BindUIText(copy,"Copy to Clipboard")
		
		if env.setclipboard then
			copy.TextColor3 = Color3.new(1,1,1)
			copy.Interactable = true
		else
			copy.TextColor3 = Color3.new(0.5,0.5,0.5)
			copy.Interactable = false
		end

		if env.setclipboard then
			copyTabs = CopyTabs.attach(window.GuiElems.Content,copy,codeFrame,env.setclipboard,Main)
		end
		ScriptViewer.RefreshLanguage = function() if copyTabs then copyTabs.refreshLanguage() end end

		local save = Instance.new("TextButton",window.GuiElems.Content)
		save.BackgroundTransparency = 1
		save.TextScaled = false
		save.TextSize = 14
		save.Font = Enum.Font.GothamMedium
		save.AutoButtonColor = false
		save.Size = UDim2.new(0.33,0,0,32)
		save.Position = UDim2.new(0.33,0,0,0)
		Main.BindUIText(save,"Save to File")
		save.TextColor3 = Color3.new(1,1,1)
		
		if env.writefile then
			save.TextColor3 = Color3.new(1,1,1)
			save.Interactable = true
		else
			save.TextColor3 = Color3.new(0.5,0.5,0.5)
			--save.Interactable = false
		end

		save.MouseButton1Click:Connect(function()
			local source = codeFrame:GetText()
			local filename = "Place_"..game.PlaceId.."_Script_"..os.time()..".txt"

			Lib.SaveAsPrompt(filename,source)
			--env.writefile(filename,source)
		end)
		
		dumpbtn = Instance.new("TextButton",window.GuiElems.Content)
		dumpbtn.BackgroundTransparency = 1
		dumpbtn.TextScaled = false
		dumpbtn.TextSize = 14
		dumpbtn.Font = Enum.Font.GothamMedium
		dumpbtn.AutoButtonColor = false
		dumpbtn.Position = UDim2.new(0.7,0,0,0)
		dumpbtn.Size = UDim2.new(0.3,0,0,32)
		Main.BindUIText(dumpbtn,"Dump Functions")
		dumpbtn.TextColor3 = Color3.new(0.5,0.5,0.5)
		
		if env.getgc then
			dumpbtn.TextColor3 = Color3.new(1,1,1)
			dumpbtn.Interactable = true
		else
			dumpbtn.TextColor3 = Color3.new(0.5,0.5,0.5)
			dumpbtn.Interactable = false
		end

		dumpbtn.MouseButton1Click:Connect(function()
			if PreviousScr ~= nil then
				pcall(ScriptViewer.DumpFunctions, PreviousScr)
			end
		end)
		
		-- Buttons below the editor
		
		
		execute = Instance.new("TextButton",window.GuiElems.Content)
		execute.BackgroundTransparency = 1
		execute.Size = UDim2.new(0.5,0,0,30)
		execute.Position = UDim2.new(0,0,1,-52)
		Main.BindUIText(execute,"Execute")
		execute.TextColor3 = Color3.new(1,1,1)
		
		if env.loadstring then
			execute.TextColor3 = Color3.new(1,1,1)
			execute.Interactable = true
		else
			execute.TextColor3 = Color3.new(0.5,0.5,0.5)
			execute.Interactable = false
		end

		execute.MouseButton1Click:Connect(function()
			local source = codeFrame:GetText()
			env.loadstring(source)()
		end)

		clear = Instance.new("TextButton",window.GuiElems.Content)
		clear.BackgroundTransparency = 1
		clear.Size = UDim2.new(0.5,0,0,30)
		clear.Position = UDim2.new(0.5,0,1,-52)
		Main.BindUIText(clear,"Clear")
		clear.TextColor3 = Color3.new(1,1,1)

		local palette = {
			panel = Color3.fromRGB(20, 27, 39),
			button = Color3.fromRGB(34, 47, 66),
			buttonHover = Color3.fromRGB(46, 64, 88),
			accent = Color3.fromRGB(42, 201, 190),
			text = Color3.fromRGB(232, 241, 250),
			muted = Color3.fromRGB(151, 174, 199),
		}
		window.GuiElems.Content.BackgroundColor3 = palette.panel
		local function styleAction(button, primary)
			button.BackgroundTransparency = 0
			button.BackgroundColor3 = primary and palette.accent or palette.button
			button.BorderSizePixel = 0
			button.TextColor3 = primary and Color3.fromRGB(12, 27, 37) or palette.text
			button.TextSize = 14
			button.Font = Enum.Font.GothamMedium
			button.AutoButtonColor = false
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 7)
			corner.Parent = button
			button.MouseEnter:Connect(function()
				button.BackgroundColor3 = primary and Color3.fromRGB(74, 222, 204) or palette.buttonHover
			end)
			button.MouseLeave:Connect(function()
				button.BackgroundColor3 = primary and palette.accent or palette.button
			end)
		end
		for _, action in ipairs({copy, save, dumpbtn, execute, clear}) do
			styleAction(action, action == execute)
		end
		copy.Position = UDim2.new(0, 8, 0, 6)
		copy.Size = UDim2.new(0.333, -12, 0, 26)
		save.Position = UDim2.new(0.333, 4, 0, 6)
		save.Size = UDim2.new(0.334, -8, 0, 26)
		dumpbtn.Position = UDim2.new(0.667, 4, 0, 6)
		dumpbtn.Size = UDim2.new(0.333, -12, 0, 26)
		execute.Position = UDim2.new(0, 8, 1, -39)
		execute.Size = UDim2.new(0.5, -12, 0, 30)
		clear.Position = UDim2.new(0.5, 4, 1, -39)
		clear.Size = UDim2.new(0.5, -12, 0, 30)
		codeFrame.Frame.Position = UDim2.new(0, 0, 0, 38)
		codeFrame.Frame.Size = UDim2.new(1, 0, 1, -84)

		statusLabel = Instance.new("TextLabel", window.GuiElems.Content)
		statusLabel.Name = "SourceStatus"
		statusLabel.Size = UDim2.new(1, -12, 0, 22)
		statusLabel.Position = UDim2.new(0, 6, 1, -22)
		statusLabel.BackgroundTransparency = 1
		statusLabel.TextXAlignment = Enum.TextXAlignment.Left
		statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
		statusLabel.TextSize = 12
		statusLabel.TextColor3 = Color3.fromRGB(153, 184, 213)
		statusLabel.Text = Main.UIText("SIRE ready")
		clear.Activated:Connect(function()
			sourceGeneration += 1
			if copyTabs then copyTabs.reset() end
			codeFrame:SetText("")
			statusLabel.Text = Main.UIText("SIRE ready")
		end)
		window.OnDeactivate:Connect(function() sourceGeneration += 1 end)
		if Main.BindUIText then
			Main.BindUIText(copy,"Copy to Clipboard")
			Main.BindUIText(save,"Save to File")
			Main.BindUIText(dumpbtn,"Dump Functions")
			Main.BindUIText(execute,"Execute")
			Main.BindUIText(clear,"Clear")
		end
	end
	
	ScriptViewer.ViewScript = function(scr)
		sourceGeneration += 1
		if copyTabs then copyTabs.reset() end
		local generation = sourceGeneration
		local oldtick = tick()
		local s,source = pcall(env.decompile or function() end,scr)

		if generation ~= sourceGeneration then return end
		if not s or type(source) ~= "string" then
			statusLabel.Text = Main.UIText("Source unavailable")
			PreviousScr = nil
			dumpbtn.TextColor3 = Color3.new(0.5,0.5,0.5)
			source = "-- Unable to view source.\n"
			source = source .. "-- Script Path: "..getPath(scr).."\n"
			if (scr.ClassName == "Script" and (scr.RunContext == Enum.RunContext.Legacy or scr.RunContext == Enum.RunContext.Server)) or not scr:IsA("LocalScript") then
				source = source .. "-- Reason: The script is not running on client. (attempt to decompile ServerScript or 'Script' with RunContext Server)\n"
			elseif not env.decompile then
				source = source .. "-- Reason: Your executor does not support decompiler. (missing 'decompile' function)\n"
			else
				source = source .. "-- Reason: Unknown\n"
			end
			source = source .. "-- Executor: "..executorName.." ("..executorVersion..")"
		else
			PreviousScr = scr
			dumpbtn.TextColor3 = Color3.new(1,1,1)

			local decompiled = source
			statusLabel.Text = Main.UIText("SIRE: analyzing source...")
			codeFrame:SetText("-- Analyzing source...")
			window:Show()
			local elapsed = tick() - oldtick
			local ok, renamed, reason, count = pcall(function()
				return analyzeDisplaySource(decompiled, function() task.wait() end, function() return generation == sourceGeneration end)
			end)
			if generation ~= sourceGeneration then return end
			if ok and type(renamed) == "string" then
				decompiled = renamed
				statusLabel.Text = (count or 0) > 0 and ("SIRE: " .. count .. " " .. Main.UIText("verified token edits")) or Main.UIText("SIRE: original preserved")
			else
				statusLabel.Text = Main.UIText("SIRE: original preserved")
			end

			source = "-- Script Path: "..getPath(scr).."\n"
			source = source .. "-- Took "..tostring(math.floor( elapsed * 100) / 100).."s to decompile.\n"
			source = source .. "-- Executor: "..executorName.." ("..executorVersion..")\n\n"

			source = source .. decompiled

			oldtick = nil
			decompiled = nil
		end

		codeFrame:SetText(source)
		if copyTabs then copyTabs.prepare() end
		window:Show()
	end

	return ScriptViewer
end

-- TODO: Remove when open source
if gethsfuncs then
	_G.moduleData = {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
else
	return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end
end,
["Console"] = function()
--[[
	Console Module
]]
-- Common Locals
local Main,Lib,Apps,Settings -- Main Containers
local Explorer, Properties, ScriptViewer, Notebook -- Major Apps
local API,RMD,env,service,plr,create,createSimple -- Main Locals

local function initDeps(data)
	Main = data.Main
	Lib = data.Lib
	Apps = data.Apps
	Settings = data.Settings

	API = data.API
	RMD = data.RMD
	env = data.env
	service = data.service
	plr = data.plr
	create = data.create
	createSimple = data.createSimple
end

local function initAfterMain()
	Explorer = Apps.Explorer
	Properties = Apps.Properties
	ScriptViewer = Apps.ScriptViewer
	Notebook = Apps.Notebook
end

local function main()
	local Console = {}

	local window,ConsoleFrame

	local OutputLimit = 500 -- Same as Roblox Console.


	-- Instances: 29 | Scripts: 1 | Modules: 1 | Tags: 0
	local G2L = {};

	-- StarterGui.ScreenGui
	window = Lib.Window.new()
	window:SetTitle("Console")
	window:Resize(500,400)
	Console.Window = window

	-- StarterGui.ScreenGui.Console
	ConsoleFrame = Instance.new("ImageButton", window.GuiElems.Content);
	ConsoleFrame["BorderSizePixel"] = 0;
	ConsoleFrame["AutoButtonColor"] = false;
	ConsoleFrame["BackgroundTransparency"] = 1;
	ConsoleFrame["BackgroundColor3"] = Color3.fromRGB(47, 47, 47);
	ConsoleFrame["Selectable"] = false;
	ConsoleFrame["Size"] = UDim2.new(1,0,1,0);
	ConsoleFrame["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	ConsoleFrame["Name"] = [[Console]];
	ConsoleFrame["Position"] = UDim2.new(0,0,0,0);


	-- StarterGui.ScreenGui.Console.CommandLine
	G2L["3"] = Lib.Frame.new().Gui--Instance.new("Frame", ConsoleFrame);
	G2L["3"].Parent = ConsoleFrame
	G2L["3"]["BorderSizePixel"] = 0;
	G2L["3"]["BackgroundColor3"] = Color3.fromRGB(37, 37, 37);
	G2L["3"]["AnchorPoint"] = Vector2.new(0.5, 1);
	G2L["3"]["ClipsDescendants"] = true;
	G2L["3"]["Size"] = UDim2.new(1, -8, 0, 22);
	G2L["3"]["Position"] = UDim2.new(0.5, 0, 1, -5);
	G2L["3"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["3"]["Name"] = [[CommandLine]];


	-- StarterGui.ScreenGui.Console.CommandLine.UIStroke
	G2L["4"] = Instance.new("UIStroke", G2L["3"]);
	G2L["4"]["Transparency"] = 0.65;
	G2L["4"]["Thickness"] = 1.25;


	-- StarterGui.ScreenGui.Console.CommandLine.ScrollingFrame
	G2L["5"] = Instance.new("ScrollingFrame", G2L["3"]);
	G2L["5"]["Active"] = true;
	G2L["5"]["ScrollingDirection"] = Enum.ScrollingDirection.X;
	G2L["5"]["BorderSizePixel"] = 0;
	G2L["5"]["CanvasSize"] = UDim2.new(0, 0, 0, 0);
	G2L["5"]["ElasticBehavior"] = Enum.ElasticBehavior.Never;
	G2L["5"]["TopImage"] = [[rbxasset://textures/ui/Scroll/scroll-middle.png]];
	G2L["5"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["5"]["HorizontalScrollBarInset"] = Enum.ScrollBarInset.Always;
	G2L["5"]["BottomImage"] = [[rbxasset://textures/ui/Scroll/scroll-middle.png]];
	G2L["5"]["AutomaticCanvasSize"] = Enum.AutomaticSize.X;
	G2L["5"]["Size"] = UDim2.new(1, 0, 1, 0);
	G2L["5"]["ScrollBarImageColor3"] = Color3.fromRGB(57, 57, 57);
	G2L["5"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["5"]["ScrollBarThickness"] = 2;
	G2L["5"]["BackgroundTransparency"] = 1;

	-- StarterGui.ScreenGui.Console.CommandLine.ScrollingFrame.TextBox
	G2L["6"] = Instance.new("TextBox", G2L["5"]);
	G2L["6"]["CursorPosition"] = -1;
	G2L["6"]["TextXAlignment"] = Enum.TextXAlignment.Left;
	G2L["6"]["PlaceholderColor3"] = Color3.fromRGB(211, 211, 211);
	G2L["6"]["BorderSizePixel"] = 0;
	G2L["6"]["TextSize"] = 13;
	G2L["6"]["TextColor3"] = Color3.fromRGB(211, 211, 211);
	G2L["6"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["6"]["FontFace"] = Font.new([[rbxasset://fonts/families/Inconsolata.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	G2L["6"]["AutomaticSize"] = Enum.AutomaticSize.X;
	G2L["6"]["ClearTextOnFocus"] = false;
	G2L["6"]["PlaceholderText"] = [[Run a command]];
	G2L["6"]["Size"] = UDim2.new(0, 246, 0, 22);
	G2L["6"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["6"]["Text"] = [[]];
	G2L["6"]["BackgroundTransparency"] = 1;


	-- StarterGui.ScreenGui.Console.CommandLine.ScrollingFrame.TextBox.UIPadding
	G2L["7"] = Instance.new("UIPadding", G2L["6"]);
	G2L["7"]["PaddingLeft"] = UDim.new(0, 7);


	-- StarterGui.ScreenGui.Console.CommandLine.ScrollingFrame.Highlight
	G2L["8"] = Instance.new("TextLabel", G2L["5"]);
	G2L["8"]["Interactable"] = false;
	G2L["8"]["ZIndex"] = 2;
	G2L["8"]["BorderSizePixel"] = 0;
	G2L["8"]["TextSize"] = 13;
	G2L["8"]["TextXAlignment"] = Enum.TextXAlignment.Left;
	G2L["8"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["8"]["FontFace"] = Font.new([[rbxasset://fonts/families/Inconsolata.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	G2L["8"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["8"]["BackgroundTransparency"] = 1;
	G2L["8"]["RichText"] = true;
	G2L["8"]["Size"] = UDim2.new(0, 246, 0, 22);
	G2L["8"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["8"]["Text"] = [[]];
	G2L["8"]["Selectable"] = true;
	G2L["8"]["AutomaticSize"] = Enum.AutomaticSize.X;
	G2L["8"]["Name"] = [[Highlight]];


	-- StarterGui.ScreenGui.Console.CommandLine.ScrollingFrame.Highlight.UIPadding
	G2L["9"] = Instance.new("UIPadding", G2L["8"]);
	G2L["9"]["PaddingLeft"] = UDim.new(0, 7);

	G2L["backgroundOutput"] = Instance.new("Frame", ConsoleFrame);
	G2L["backgroundOutput"]["BorderSizePixel"] = 0;
	G2L["backgroundOutput"]["BackgroundColor3"] = Color3.fromRGB(36, 36, 36);
	G2L["backgroundOutput"]["Name"] = [[BackgroundOutput]];
	G2L["backgroundOutput"]["AnchorPoint"] = Vector2.new(0, 0);
	G2L["backgroundOutput"]["Size"] = UDim2.new(1, -8, 1, -55);
	G2L["backgroundOutput"]["Position"] = UDim2.new(0, 4, 0, 23);
	G2L["backgroundOutput"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["backgroundOutput"]["ZIndex"] = 1;

	local scrollbar = Lib.ScrollBar.new()
	scrollbar.Gui.Parent = ConsoleFrame
	scrollbar.Gui.Size = UDim2.new(0, 16, 1, -55);
	scrollbar.Gui.Position = UDim2.new(1, -20,0, 23);
	scrollbar.Gui.Up.ZIndex = 3
	scrollbar.Gui.Down.ZIndex = 3

	-- StarterGui.ScreenGui.Console.Output
	G2L["a"] = Instance.new("ScrollingFrame", ConsoleFrame);
	G2L["a"]["Active"] = true;
	G2L["a"]["BorderSizePixel"] = 0;
	G2L["a"]["CanvasSize"] = UDim2.new(0, 0, 0, 0);
	G2L["a"]["TopImage"] = '';
	G2L["a"]["BackgroundColor3"] = Color3.fromRGB(36, 36, 36);
	G2L["a"].BackgroundTransparency = 1
	G2L["a"]["Name"] = [[Output]];
	G2L["a"]["ScrollBarImageTransparency"] = 0;
	G2L["a"]["BottomImage"] = '';
	G2L["a"]["AnchorPoint"] = Vector2.new(0, 0);
	G2L["a"]["AutomaticCanvasSize"] = Enum.AutomaticSize.Y;
	G2L["a"]["Size"] = UDim2.new(1, -8, 1, -55);
	G2L["a"]["Position"] = UDim2.new(0, 4, 0, 23);
	G2L["a"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["a"].ScrollBarImageColor3 = Color3.fromRGB(70, 70, 70)
	G2L["a"]["ScrollBarThickness"] = 16;
	G2L["a"]["ZIndex"] = 1;

	G2L["a"]:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
		if G2L["a"].AbsoluteCanvasSize ~= G2L["a"].AbsoluteWindowSize then
			scrollbar.Gui.Visible = true
		else
			scrollbar.Gui.Visible = false
		end
	end)

	-- StarterGui.ScreenGui.Console.Output.UIListLayout
	G2L["b"] = Instance.new("UIListLayout", G2L["a"]);
	G2L["b"]["SortOrder"] = Enum.SortOrder.LayoutOrder;


	-- StarterGui.ScreenGui.Console.Output.UIStroke
	G2L["c"] = Instance.new("UIStroke", G2L["a"]);
	G2L["c"]["Transparency"] = 0.7;
	G2L["c"]["Thickness"] = 1.25;
	G2L["c"]["Color"] = Color3.fromRGB(12, 12, 12);


	-- StarterGui.ScreenGui.Console.Output.OutputTextSize
	G2L["d"] = Instance.new("NumberValue", G2L["a"]);
	G2L["d"]["Name"] = [[OutputTextSize]];
	G2L["d"]["Value"] = 15;


	-- StarterGui.ScreenGui.Console.Output.OutputLimit
	G2L["e"] = Instance.new("NumberValue", G2L["a"]);
	G2L["e"]["Name"] = [[OutputLimit]];
	G2L["e"]["Value"] = OutputLimit;


	-- StarterGui.ScreenGui.Console.Output.UIPadding
	G2L["f"] = Instance.new("UIPadding", G2L["a"]);
	G2L["f"]["PaddingTop"] = UDim.new(0, 2);


	-- StarterGui.ScreenGui.Console.TextSizeBox
	G2L["10"] = Instance.new("Frame", ConsoleFrame);
	G2L["10"]["BorderSizePixel"] = 0;
	G2L["10"]["BackgroundColor3"] = Color3.fromRGB(37, 37, 37);
	G2L["10"]["ClipsDescendants"] = true;
	G2L["10"]["Size"] = UDim2.new(0, 37, 0, 15);
	G2L["10"]["Position"] = UDim2.new(0, 4, 0, 4);
	G2L["10"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["10"]["Name"] = [[TextSizeBox]];


	-- StarterGui.ScreenGui.Console.TextSizeBox.TextBox
	G2L["11"] = Instance.new("TextBox", G2L["10"]);
	G2L["11"]["PlaceholderColor3"] = Color3.fromRGB(108, 108, 108);
	G2L["11"]["BorderSizePixel"] = 0;
	G2L["11"]["TextWrapped"] = true;
	G2L["11"]["TextSize"] = 15;
	G2L["11"]["TextColor3"] = Color3.fromRGB(211, 211, 211);
	G2L["11"]["TextScaled"] = true;
	G2L["11"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["11"]["FontFace"] = Font.new([[rbxasset://fonts/families/Inconsolata.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	G2L["11"]["PlaceholderText"] = [[Size]];
	G2L["11"]["Size"] = UDim2.new(1, 0, 1, 0);
	G2L["11"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["11"]["Text"] = [[]];
	G2L["11"]["BackgroundTransparency"] = 1;


	-- StarterGui.ScreenGui.Console.TextSizeBox.TextBox.UIPadding
	G2L["12"] = Instance.new("UIPadding", G2L["11"]);
	G2L["12"]["PaddingTop"] = UDim.new(0, 2);
	G2L["12"]["PaddingRight"] = UDim.new(0, 5);
	G2L["12"]["PaddingLeft"] = UDim.new(0, 5);
	G2L["12"]["PaddingBottom"] = UDim.new(0, 2);


	-- StarterGui.ScreenGui.Console.TextSizeBox.UIStroke
	G2L["13"] = Instance.new("UIStroke", G2L["10"]);
	G2L["13"]["Transparency"] = 0.65;
	G2L["13"]["Thickness"] = 1.25;


	-- StarterGui.ScreenGui.Console.Clear
	G2L["14"] = Instance.new("ImageButton", ConsoleFrame);
	G2L["14"]["BorderSizePixel"] = 0;
	G2L["14"]["BackgroundColor3"] = Color3.fromRGB(57, 57, 57);
	G2L["14"]["Size"] = UDim2.new(0, 37, 0, 15);
	G2L["14"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["14"]["Name"] = [[Clear]];
	G2L["14"]["Position"] = UDim2.new(1, -42, 0, 4);


	-- StarterGui.ScreenGui.Console.Clear.TextLabel
	G2L["15"] = Instance.new("TextLabel", G2L["14"]);
	G2L["15"]["TextWrapped"] = true;
	G2L["15"]["Interactable"] = false;
	G2L["15"]["BorderSizePixel"] = 0;
	G2L["15"]["TextSize"] = 20;
	G2L["15"]["TextScaled"] = true;
	G2L["15"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["15"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	G2L["15"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["15"]["BackgroundTransparency"] = 1;
	G2L["15"]["Size"] = UDim2.new(1, 0, 1, 0);
	G2L["15"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["15"]["Text"] = [[Clear]];


	-- StarterGui.ScreenGui.Console.Clear.UIPadding
	G2L["16"] = Instance.new("UIPadding", G2L["14"]);
	G2L["16"]["PaddingTop"] = UDim.new(0, 1);
	G2L["16"]["PaddingBottom"] = UDim.new(0, 1);


	-- StarterGui.ScreenGui.Console.OutputTemplate
	G2L["17"] = Instance.new("TextBox", ConsoleFrame);
	G2L["17"]["Visible"] = false;
	G2L["17"]["Active"] = false;
	G2L["17"]["Name"] = [[OutputTemplate]];
	G2L["17"]["TextXAlignment"] = Enum.TextXAlignment.Left;
	G2L["17"]["BorderSizePixel"] = 0;
	G2L["17"]["TextEditable"] = false;
	G2L["17"]["TextWrapped"] = true;
	G2L["17"]["TextSize"] = 15;
	G2L["17"]["TextColor3"] = Color3.fromRGB(171, 171, 171);
	G2L["17"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["17"]["RichText"] = true;
	G2L["17"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	G2L["17"]["AutomaticSize"] = Enum.AutomaticSize.Y;
	G2L["17"]["Selectable"] = false;
	G2L["17"]["ClearTextOnFocus"] = false;
	G2L["17"]["Size"] = UDim2.new(1, 0, 0, 1);
	G2L["17"]["Position"] = UDim2.new(0, 20, 0, 0);
	G2L["17"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["17"]["Text"] = [[(timestamp) <font color="rgb(255, 255, 255)">Output</font>]];
	G2L["17"]["BackgroundTransparency"] = 1;


	-- StarterGui.ScreenGui.Console.OutputTemplate.UIPadding
	G2L["18"] = Instance.new("UIPadding", G2L["17"]);
	G2L["18"]["PaddingRight"] = UDim.new(0, 6);
	G2L["18"]["PaddingLeft"] = UDim.new(0, 6);


	-- StarterGui.ScreenGui.Console.CtrlScroll
	G2L["19"] = Instance.new("ImageButton", ConsoleFrame);
	G2L["19"]["BorderSizePixel"] = 0;
	G2L["19"]["BackgroundColor3"] = Color3.fromRGB(57, 57, 57);
	G2L["19"]["Size"] = UDim2.new(0, 60, 0, 15);
	G2L["19"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["19"]["Name"] = [[CtrlScroll]];
	G2L["19"]["Position"] = UDim2.new(0, 46, 0, 4);


	-- StarterGui.ScreenGui.Console.CtrlScroll.TextLabel
	G2L["1a"] = Instance.new("TextLabel", G2L["19"]);
	G2L["1a"]["TextWrapped"] = true;
	G2L["1a"]["Interactable"] = false;
	G2L["1a"]["BorderSizePixel"] = 0;
	G2L["1a"]["TextSize"] = 20;
	G2L["1a"]["TextScaled"] = true;
	G2L["1a"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["1a"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	G2L["1a"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["1a"]["BackgroundTransparency"] = 1;
	G2L["1a"]["Size"] = UDim2.new(1, 0, 1, 0);
	G2L["1a"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["1a"]["Text"] = [[Ctrl Scroll]];


	-- StarterGui.ScreenGui.Console.CtrlScroll.UIPadding
	G2L["1b"] = Instance.new("UIPadding", G2L["19"]);
	G2L["1b"]["PaddingTop"] = UDim.new(0, 1);
	G2L["1b"]["PaddingBottom"] = UDim.new(0, 1);

	-- StarterGui.ScreenGui.Console.AutoScroll
	G2L["20"] = Instance.new("ImageButton", ConsoleFrame);
	G2L["20"]["BorderSizePixel"] = 0;
	G2L["20"]["BackgroundColor3"] = Color3.fromRGB(57, 57, 57);
	G2L["20"]["Size"] = UDim2.new(0, 60, 0, 15);
	G2L["20"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["20"]["Name"] = [[AutoScroll]];
	G2L["20"]["Position"] = UDim2.new(0, 110, 0, 4);


	-- StarterGui.ScreenGui.Console.AutoScroll.TextLabel
	G2L["1e"] = Instance.new("TextLabel", G2L["20"]);
	G2L["1e"]["TextWrapped"] = true;
	G2L["1e"]["Interactable"] = false;
	G2L["1e"]["BorderSizePixel"] = 0;
	G2L["1e"]["TextSize"] = 20;
	G2L["1e"]["TextScaled"] = true;
	G2L["1e"]["BackgroundColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["1e"]["FontFace"] = Font.new([[rbxasset://fonts/families/SourceSansPro.json]], Enum.FontWeight.Regular, Enum.FontStyle.Normal);
	G2L["1e"]["TextColor3"] = Color3.fromRGB(255, 255, 255);
	G2L["1e"]["BackgroundTransparency"] = 1;
	G2L["1e"]["Size"] = UDim2.new(1, 0, 1, 0);
	G2L["1e"]["BorderColor3"] = Color3.fromRGB(0, 0, 0);
	G2L["1e"]["Text"] = [[Auto Scroll]];


	-- StarterGui.ScreenGui.Console.AutoScroll.UIPadding
	G2L["1f"] = Instance.new("UIPadding", G2L["20"]);
	G2L["1f"]["PaddingTop"] = UDim.new(0, 1);
	G2L["1f"]["PaddingBottom"] = UDim.new(0, 1);


	-- StarterGui.ScreenGui.ConsoleHandler
	G2L["1c"] = Instance.new("LocalScript", G2L["1"]);
	G2L["1c"]["Name"] = [[ConsoleHandler]];


	-- StarterGui.ScreenGui.ConsoleHandler.SyntaxHighlighter
	G2L["1d"] = Instance.new("ModuleScript", G2L["1c"]);
	G2L["1d"]["Name"] = [[SyntaxHighlighter]];


	-- Require G2L wrapper
	local G2L_REQUIRE = require;
	local G2L_MODULES = {};
	local function require(Module)
		local ModuleState = G2L_MODULES[Module];
		if ModuleState then
			if not ModuleState.Required then
				ModuleState.Required = true;
				ModuleState.Value = ModuleState.Closure();
			end
			return ModuleState.Value;
		end;
		return G2L_REQUIRE(Module);
	end

	G2L_MODULES[G2L["1d"]] = {
		Closure = function()
			local script = G2L["1d"];local highlighter = {}
			local keywords = {
				lua = {
					"and", "break", "or", "else", "elseif", "if", "then", "until", "repeat", "while", "do", "for", "in", "end",
					"local", "return", "function", "export"
				},
				rbx = {
					"game", "workspace", "script", "math", "string", "table", "task", "wait", "select", "next", "Enum",
					"error", "warn", "tick", "assert", "shared", "loadstring", "tonumber", "tostring", "type",
					"typeof", "unpack", "print", "Instance", "CFrame", "Vector3", "Vector2", "Color3", "UDim", "UDim2", "Ray", "BrickColor",
					"OverlapParams", "RaycastParams", "Axes", "Random", "Region3", "Rect", "TweenInfo",
					"collectgarbage", "not", "utf8", "pcall", "xpcall", "_G", "setmetatable", "getmetatable", "os", "pairs", "ipairs"
				},
				exploit = {
					"hookmetamethod", "hookfunction", "getgc", "filtergc", "Drawing", "getgenv", "getsenv", "getrenv", "getfenv", "setfenv",
					"decompile", "saveinstance", "getrawmetatable", "setrawmetatable", "checkcaller", "cloneref", "clonefunction",
					"iscclosure", "islclosure", "isexecutorclosure", "newcclosure", "getfunctionhash", "crypt", "writefile", "appendfile", "loadfile", "readfile", "listfiles",
					"makefolder", "isfolder", "isfile", "delfile", "delfolder", "getcustomasset", "fireclickdetector", "firetouchinterest", "fireproximityprompt"
				},
				operators = {
					"#", "+", "-", "*", "%", "/", "^", "=", "~", "=", "<", ">", ",", ".", "(", ")", "{", "}", "[", "]", ";", ":"
				}
			}

			local colors = {
				numbers = Color3.fromRGB(255, 198, 0),
				boolean = Color3.fromRGB(255, 198, 0),
				operator = Color3.fromRGB(204, 204, 204),
				lua = Color3.fromRGB(132, 214, 247),
				exploit = Color3.fromRGB(171, 84, 247),
				rbx = Color3.fromRGB(248, 109, 124),
				str = Color3.fromRGB(173, 241, 132),
				comment = Color3.fromRGB(102, 102, 102),
				null = Color3.fromRGB(255, 198, 0),
				call = Color3.fromRGB(253, 251, 172),
				self_call = Color3.fromRGB(253, 251, 172),
				local_color = Color3.fromRGB(248, 109, 115),
				function_color = Color3.fromRGB(248, 109, 115),
				self_color = Color3.fromRGB(248, 109, 115),
				local_property = Color3.fromRGB(97, 161, 241),
			}

			local function createKeywordSet(keywords)
				local keywordSet = {}
				for _, keyword in ipairs(keywords) do
					keywordSet[keyword] = true
				end
				return keywordSet
			end

			local luaSet = createKeywordSet(keywords.lua)
			local exploitSet = createKeywordSet(keywords.exploit)
			local rbxSet = createKeywordSet(keywords.rbx)
			local operatorsSet = createKeywordSet(keywords.operators)

			local function getHighlight(tokens, index)
				local token = tokens[index]

				if colors[token .. "_color"] then
					return colors[token .. "_color"]
				end

				if tonumber(token) then
					return colors.numbers
				elseif token == "nil" then
					return colors.null
				elseif token:sub(1, 2) == "--" then
					return colors.comment
				elseif operatorsSet[token] then
					return colors.operator
				elseif luaSet[token] then
					return colors.rbx
				elseif rbxSet[token] then
					return colors.lua
				elseif exploitSet[token] then
					return colors.exploit
				elseif token:sub(1, 1) == "\"" or token:sub(1, 1) == "\'" then
					return colors.str
				elseif token == "true" or token == "false" then
					return colors.boolean
				end

				if tokens[index + 1] == "(" then
					if tokens[index - 1] == ":" then
						return colors.self_call
					end

					return colors.call
				end

				if tokens[index - 1] == "." then
					if tokens[index - 2] == "Enum" then
						return colors.rbx
					end

					return colors.local_property
				end
			end

			function highlighter.run(source)
				local tokens = {}
				local currentToken = ""

				local inString = false
				local inComment = false
				local commentPersist = false

				for i = 1, #source do
					local character = source:sub(i, i)

					if inComment then
						if character == "\n" and not commentPersist then
							table.insert(tokens, currentToken)
							table.insert(tokens, character)
							currentToken = ""

							inComment = false
						elseif source:sub(i - 1, i) == "]]" and commentPersist then
							currentToken ..= "]"

							table.insert(tokens, currentToken)
							currentToken = ""

							inComment = false
							commentPersist = false
						else
							currentToken = currentToken .. character
						end
					elseif inString then
						if character == inString and source:sub(i-1, i-1) ~= "\\" or character == "\n" then
							currentToken = currentToken .. character
							inString = false
						else
							currentToken = currentToken .. character
						end
					else
						if source:sub(i, i + 1) == "--" then
							table.insert(tokens, currentToken)
							currentToken = "-"
							inComment = true
							commentPersist = source:sub(i + 2, i + 3) == "[["
						elseif character == "\"" or character == "\'" then
							table.insert(tokens, currentToken)
							currentToken = character
							inString = character
						elseif operatorsSet[character] then
							table.insert(tokens, currentToken)
							table.insert(tokens, character)
							currentToken = ""
						elseif character:match("[%w_]") then
							currentToken = currentToken .. character
						else
							table.insert(tokens, currentToken)
							table.insert(tokens, character)
							currentToken = ""
						end
					end
				end

				table.insert(tokens, currentToken)

				local highlighted = {}

				for i, token in ipairs(tokens) do
					local highlight = getHighlight(tokens, i)

					if highlight then
						local syntax = string.format("<font color = \"#%s\">%s</font>", highlight:ToHex(), token:gsub("<", "&lt;"):gsub(">", "&gt;"))

						table.insert(highlighted, syntax)
					else
						table.insert(highlighted, token)
					end
				end

				return table.concat(highlighted)
			end

			return highlighter
		end;
	};

	Console.Init = function()
		-- StarterGui.ScreenGui.ConsoleHandler

		local CtrlScroll = false
		local AutoScroll = false

		local LogService = game:GetService("LogService")
		local Players = game:GetService("Players")
		local LocalPlayer = Players.LocalPlayer
		local Mouse = LocalPlayer:GetMouse()
		local UserInputService = game:GetService("UserInputService")
		local RunService = game:GetService("RunService")

		local Console = ConsoleFrame
		local SyntaxHighlightingModule = require(G2L["1c"].SyntaxHighlighter)
		local OutputTextSize = Console.Output.OutputTextSize

		local function Tween(obj, info, prop)
			local tween = game:GetService("TweenService"):Create(obj, info, prop)
			tween:Play()
			return tween
		end



		-- MOUSE STUFFS

		if CtrlScroll == true then
			Console.CtrlScroll.BackgroundColor3 = Color3.fromRGB(11, 90, 175)
		elseif CtrlScroll == false then
			Console.CtrlScroll.BackgroundColor3 = Color3.fromRGB(56, 56, 56)
		end
		Console.CtrlScroll.MouseButton1Click:Connect(function()
			CtrlScroll = not CtrlScroll
			if CtrlScroll == true then
				Console.CtrlScroll.BackgroundColor3 = Color3.fromRGB(11, 90, 175)
			elseif CtrlScroll == false then
				Console.CtrlScroll.BackgroundColor3 = Color3.fromRGB(56, 56, 56)
			end
		end)

		local IsHoldingCTRL = false
		UserInputService.InputBegan:Connect(function(input, gameproc)
			if not gameproc then
				if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then
					IsHoldingCTRL = true
				end
			end
		end)
		UserInputService.InputEnded:Connect(function(input, gameproc)
			if not gameproc then
				if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then
					IsHoldingCTRL = false
				end
			end
		end)

		if AutoScroll == true then
			Console.AutoScroll.BackgroundColor3 = Color3.fromRGB(11, 90, 175)
		elseif AutoScroll == false then
			Console.AutoScroll.BackgroundColor3 = Color3.fromRGB(56, 56, 56)
		end
		Console.AutoScroll.MouseButton1Click:Connect(function()
			AutoScroll = not AutoScroll
			if AutoScroll == true then
				Console.AutoScroll.BackgroundColor3 = Color3.fromRGB(11, 90, 175)
				Console.Output.CanvasPosition = Vector2.new(0, 9e9)
			elseif AutoScroll == false then
				Console.AutoScroll.BackgroundColor3 = Color3.fromRGB(56, 56, 56)
			end
		end)

		-- Console part
		local displayedOutput = {}
		local OutputLimit = Console.Output.OutputLimit

		Console.TextSizeBox.TextBox.Text = tostring(OutputTextSize.Value)

		Console.TextSizeBox.TextBox:GetPropertyChangedSignal("Text"):Connect(function()
			local tonum = tonumber(Console.TextSizeBox.TextBox.Text)
			if tonum then
				OutputTextSize.Value = tonum
			end
		end)
		OutputTextSize:GetPropertyChangedSignal("Value"):Connect(function()
			Console.TextSizeBox.TextBox.Text = tostring(OutputTextSize.Value)
		end)

		local scrollConsoleInput
		Console.Output.MouseEnter:Connect(function()
			scrollConsoleInput = UserInputService.InputChanged:Connect(function(input)
				if CtrlScroll and input.UserInputType == Enum.UserInputType.MouseWheel and IsHoldingCTRL == true then
					Console.Output.ScrollingEnabled = false
					local newTextSize = OutputTextSize.Value + input.Position.Z
					if newTextSize >= 1 then
						OutputTextSize.Value = newTextSize
					end
				else
					Console.Output.ScrollingEnabled = true
				end
			end)
		end)
		Console.Output.MouseLeave:Connect(function()
			if scrollConsoleInput then
				scrollConsoleInput:Disconnect()
				scrollConsoleInput = nil
			end
		end)


		Console.Clear.MouseButton1Click:Connect(function()
			for _, log in pairs(Console.Output:GetChildren()) do
				if log:IsA("TextBox") then
					log:Destroy()
				end
			end
		end)

		local focussedOutput

		LogService.MessageOut:Connect(function(msg, msgtype)
			local formattedText = ""
			local unformattedText = ""
			local newOutputText = Console.OutputTemplate:Clone()
			table.insert(displayedOutput, newOutputText)

			if #displayedOutput > OutputLimit.Value then
				local oldest = table.remove(displayedOutput, 1)
				if oldest and typeof(oldest) == "Instance" then
					oldest:Destroy()
				end
			end

			unformattedText = os.date("%H:%M:%S")..'   '..msg
			if msgtype == Enum.MessageType.MessageOutput then
				formattedText = os.date("%H:%M:%S")..'   <font color="rgb(204, 204, 204)">'..msg..'</font>'
				newOutputText.Text = formattedText
			elseif msgtype == Enum.MessageType.MessageWarning then
				formattedText = os.date("%H:%M:%S")..'   <b><font color="rgb(255, 142, 60)">'..msg..'</font></b>'
				newOutputText.Text = formattedText
			elseif msgtype == Enum.MessageType.MessageError then
				formattedText = os.date("%H:%M:%S")..'   <b><font color="rgb(255, 68, 68)">'..msg..'</font></b>'
				newOutputText.Text = formattedText
			elseif msgtype == Enum.MessageType.MessageInfo then
				formattedText = os.date("%H:%M:%S")..'   <font color="rgb(128, 215, 255)">'..msg..'</font>'
				newOutputText.Text = formattedText
			end

			newOutputText.TextSize = OutputTextSize.Value
			OutputTextSize:GetPropertyChangedSignal("Value"):Connect(function()
				newOutputText.TextSize = OutputTextSize.Value
			end)

			newOutputText.Focused:Connect(function()
				focussedOutput = newOutputText
				newOutputText.Text = unformattedText
			end)
			newOutputText.FocusLost:Connect(function()
				focussedOutput = nil
				newOutputText.Text = formattedText
			end)

			newOutputText.Parent = Console.Output
			newOutputText.Visible = true

			if AutoScroll then
				Console.Output.CanvasPosition = Vector2.new(0, 9e9)
			end
		end)

		Console.Output.MouseLeave:Connect(function()
			if focussedOutput then
				focussedOutput:ReleaseFocus()
			end
		end)

		Console.CommandLine.ScrollingFrame.TextBox:GetPropertyChangedSignal("Text"):Connect(function()

			local oneliner = string.gsub(Console.CommandLine.ScrollingFrame.TextBox.Text, "\n", "    ")
			Console.CommandLine.ScrollingFrame.TextBox.Text = oneliner

			Console.CommandLine.ScrollingFrame.Highlight.Text = SyntaxHighlightingModule.run(Console.CommandLine.ScrollingFrame.TextBox.Text)
		end)



		Console.CommandLine.ScrollingFrame.TextBox.FocusLost:Connect(function(enterPressed)
			if enterPressed and Console.CommandLine.ScrollingFrame.TextBox.Text ~= "" then
				print("> "..Console.CommandLine.ScrollingFrame.TextBox.Text)
				loadstring(Console.CommandLine.ScrollingFrame.TextBox.Text)()
			end
		end)
	end

	return Console
end

return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end,
["SaveInstance"] = function()
--[[
	Save Instance App Module
	
	Revival of the old dex's Save Instance
]] 

-- Common Locals
local Main,Lib,Apps,Settings -- Main Containers
local Explorer, Properties, ScriptViewer, SaveInstance, Notebook -- Major Apps
local API,RMD,env,service,plr,create,createSimple -- Main Locals

local function initDeps(data)
	Main = data.Main
	Lib = data.Lib
	Apps = data.Apps
	Settings = data.Settings

	API = data.API
	RMD = data.RMD
	env = data.env
	service = data.service
	plr = data.plr
	create = data.create
	createSimple = data.createSimple
end

local function initAfterMain()
	Explorer = Apps.Explorer
	Properties = Apps.Properties
	ScriptViewer = Apps.ScriptViewer
	SaveInstance = Apps.SaveInstance
	Notebook = Apps.Notebook
end

local function main()
	local SaveInstance = {}
	local window, ListFrame
	local fileName = "Place_"..game.PlaceId.."_"..game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name.."_{TIMESTAMP}"
	local Saving = false
	
	local SaveInstanceArgs = {
		Decompile = true,
		DecompileTimeout = 10,
		DecompileIgnore = {"Chat", "CoreGui", "CorePackages"},
		NilInstances = false,
		RemovePlayerCharacters = true,
		SavePlayers = false,
		MaxThreads = 3,
		ShowStatus = true,
		IgnoreDefaultProps = true,
		IsolateStarterPlayer = true
	}
	
	local function AddCheckbox(title, default)
		local frame = Lib.Frame.new()
		frame.Gui.Parent = ListFrame
		frame.Gui.Transparency = 1
		frame.Gui.Size = UDim2.new(1,0,0,20)
		
		local listlayout = Instance.new("UIListLayout")
		listlayout.Parent = frame.Gui
		listlayout.FillDirection = Enum.FillDirection.Horizontal
		listlayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		listlayout.VerticalAlignment = Enum.VerticalAlignment.Center
		listlayout.Padding = UDim.new(0, 10)
		
		-- Checkbox
		local checkbox = Lib.Checkbox.new()
		
		checkbox.Gui.Parent = frame.Gui
		checkbox.Gui.Size = UDim2.new(0,15,0,15)
		
		-- Label
		local label = Lib.Label.new()
		
		label.Gui.Parent = frame.Gui
		label.Gui.Size = UDim2.new(1, 0,1, -15)
		Main.BindUIText(label.Gui,title)
		label.TextTruncate = Enum.TextTruncate.AtEnd
		
		checkbox:SetState(default)
		
		return checkbox
	end
	
	local function AddTextbox(title, default, sizeX)
		default = tostring(default)
		local frame = Lib.Frame.new()
		frame.Gui.Parent = ListFrame
		frame.Gui.Transparency = 1
		frame.Gui.Size = UDim2.new(1,0,0,20)

		local listlayout = Instance.new("UIListLayout")
		listlayout.Parent = frame.Gui
		listlayout.FillDirection = Enum.FillDirection.Horizontal
		listlayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		listlayout.VerticalAlignment = Enum.VerticalAlignment.Center
		listlayout.Padding = UDim.new(0, 10)

		-- Textbox
		local textbox = Instance.new("TextBox") -- replaced cuz why Moon make every inputs only work on mouse/pc users >:( 
		textbox.BackgroundColor3 = Settings.Theme.TextBox
		textbox.BorderColor3 = Settings.Theme.Outline3
		textbox.ClearTextOnFocus = false
		textbox.TextColor3 = Settings.Theme.Text
		textbox.Font = Enum.Font.SourceSans
		textbox.TextSize = 14
		textbox.ZIndex = 2

		textbox.Parent = frame.Gui
		if sizeX and type(sizeX) == "number" then
			textbox.Size = UDim2.new(0,sizeX,0,15)
		else
			textbox.Size = UDim2.new(0,45,0,15)
		end
		
		frame.Gui.AutomaticSize = Enum.AutomaticSize.X
		textbox.AutomaticSize = Enum.AutomaticSize.X

		-- Label
		local label = Lib.Label.new()

		label.Parent = frame.Gui
		label.Size = UDim2.new(1, 0,1, -15)
		Main.BindUIText(label.Gui or label,title)
		label.TextTruncate = Enum.TextTruncate.AtEnd

		textbox.Text = default

		return {TextBox = textbox}
	end
	
	SaveInstance.Init = function()
		window = Lib.Window.new()
		window:SetTitle("Save Instance")
		window:Resize(350,350)
		SaveInstance.Window = window
		
		-- ListFrame
		
		-- Fake ScrollBar dex, because its too advanced
		ListFrame = Instance.new("ScrollingFrame")
		ListFrame.Parent = window.GuiElems.Content
		ListFrame.Size = UDim2.new(1, 0,1, -40)
		ListFrame.Position = UDim2.new(0, 0, 0, 0)
		ListFrame.Transparency = 1
		ListFrame.CanvasSize = UDim2.new(0,0,0,0)
		ListFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
		ListFrame.ScrollBarThickness = 16
		ListFrame.BottomImage = ""
		ListFrame.TopImage = ""
		ListFrame.ScrollBarImageColor3 = Color3.fromRGB(70, 70, 70)
		ListFrame.ScrollBarImageTransparency = 0
		ListFrame.ZIndex = 2
		ListFrame.BorderSizePixel = 0
		
		local scrollbar = Lib.ScrollBar.new()
		scrollbar.Gui.Parent = window.GuiElems.Content
		scrollbar.Gui.Size = UDim2.new(1, 0,1, -40)
		scrollbar.Gui.Up.ZIndex = 3
		scrollbar.Gui.Down.ZIndex = 3
		
		ListFrame:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
			if ListFrame.AbsoluteCanvasSize ~= ListFrame.AbsoluteWindowSize then
				scrollbar.Gui.Visible = true
			else
				scrollbar.Gui.Visible = false
			end
		end)
		
		local ListLayout = Instance.new("UIListLayout")
		ListLayout.Parent = ListFrame
		ListLayout.Padding = UDim.new(0, 5)
		
		local Padding = Instance.new("UIPadding")
		Padding.Parent = ListFrame
		Padding.PaddingBottom = UDim.new(0, 5)
		Padding.PaddingLeft = UDim.new(0, 10)
		Padding.PaddingRight = UDim.new(0, 10)
		Padding.PaddingTop = UDim.new(0, 5)
		
		-- Options
		
		local Decompile = AddCheckbox("Decompile Scripts (LocalScript and ModuleScript)", SaveInstanceArgs.Decompile)
		Decompile.OnInput:Connect(function()
			SaveInstanceArgs.Decompile = Decompile.Toggled
		end)
		
		local decompileTimeout = AddTextbox("Decompile Timeout (s)", SaveInstanceArgs.DecompileTimeout, 15)
		decompileTimeout.TextBox.FocusLost:Connect(function()
			SaveInstanceArgs.DecompileTimeout = tonumber(decompileTimeout.TextBox.Text)
		end)
		
		local decompileThread = AddTextbox("Decompiler Max Threads", "3", 15)
		decompileThread.TextBox.FocusLost:Connect(function()
			SaveInstanceArgs.MaxThreads = tonumber(decompileThread.TextBox.Text)
		end)
		
		local decompileIgnore = AddTextbox("Decompile Ignore", table.concat(SaveInstanceArgs.DecompileIgnore, ","), 50)
		decompileIgnore.TextBox.FocusLost:Connect(function()
			local inputText = decompileIgnore.TextBox.Text
			local rawList = string.split(inputText, ", ") or string.split(inputText, ",")
			local finalList = {}

			for _, text in ipairs(rawList) do
				local split = string.split(text, ",") or string.split(text, ", ")
				for _, textFound in ipairs(split) do
					table.insert(finalList, textFound)
				end
			end
			SaveInstanceArgs.DecompileIgnore = finalList
		end)

		
		local NilObj = AddCheckbox("Save Nil Instances", SaveInstanceArgs.NilInstances)
		NilObj.OnInput:Connect(function()
			SaveInstanceArgs.NilInstances = NilObj.Toggled
		end)

		local RemovePlayerChar = AddCheckbox("Remove Player Characters", SaveInstanceArgs.RemovePlayerCharacters)
		RemovePlayerChar.OnInput:Connect(function()
			SaveInstanceArgs.RemovePlayerCharacters = RemovePlayerChar.Toggled
		end)
		
		local SavePlayerObj = AddCheckbox("Save Player Instance", SaveInstanceArgs.SavePlayers)
		SavePlayerObj.OnInput:Connect(function()
			SaveInstanceArgs.SavePlayers = SavePlayerObj.Toggled
		end)
		
		local IsolateStarterPlr = AddCheckbox("Isolate StarterPlayer", SaveInstanceArgs.IsolateStarterPlayer)
		IsolateStarterPlr.OnInput:Connect(function()
			SaveInstanceArgs.IsolateStarterPlayer = IsolateStarterPlr.Toggled
		end)
		
		local IgnoreDefaultProps = AddCheckbox("Ignore Default Properties", SaveInstanceArgs.IgnoreDefaultProps)
		IgnoreDefaultProps.OnInput:Connect(function()
			SaveInstanceArgs.IgnoreDefaultProps = IgnoreDefaultProps.Toggled
		end)
		
		local ShowStat = AddCheckbox("Show Status", SaveInstanceArgs.ShowStatus)
		ShowStat.OnInput:Connect(function()
			SaveInstanceArgs.ShowStatus = ShowStat.Toggled
		end)
		
		
		-- Decompile buttons below
		local FilenameTextBox = Lib.ViewportTextBox.new()
		FilenameTextBox.Gui.Parent = window.GuiElems.Content
		FilenameTextBox.Size = UDim2.new(1,0, 0,20)
		FilenameTextBox.Position = UDim2.new(0,0, 1,-40)
		
		local textpadding = Instance.new("UIPadding")
		textpadding.Parent = FilenameTextBox.Gui
		textpadding.PaddingLeft = UDim.new(0, 5)
		textpadding.PaddingRight = UDim.new(0, 5)
		
		local BackgroundButton = Lib.Frame.new()
		BackgroundButton.Gui.Parent = window.GuiElems.Content
		BackgroundButton.Size = UDim2.new(1,0, 0,20)
		BackgroundButton.Position = UDim2.new(0,0, 1,-20)
		
		local LabelButton = Lib.Label.new()
		LabelButton.Gui.Parent = window.GuiElems.Content
		LabelButton.Size = UDim2.new(1,0, 0,20)
		LabelButton.Position = UDim2.new(0,0, 1,-20)
		Main.BindUIText(LabelButton.Gui,"Save")
		LabelButton.Gui.TextXAlignment = Enum.TextXAlignment.Center
		
		local Button = Instance.new("TextButton")
		Button.Parent = BackgroundButton.Gui
		Button.Size = UDim2.new(1,0, 1,0)
		Button.Position = UDim2.new(0,0, 0,0)
		Button.Transparency = 1
		
		FilenameTextBox.TextBox.Text = fileName
		Button.MouseButton1Click:Connect(function()
			local fileName = FilenameTextBox.TextBox.Text:gsub("{TIMESTAMP}", os.date("%d-%m-%Y_%H-%M-%S"))
			window:SetTitle("Save Instance - Saving")
			local s, result = pcall(env.saveinstance, game, fileName, SaveInstanceArgs)
			if s then
				window:SetTitle("Save Instance - Saved")
			else
				window:SetTitle("Save Instance - Error")
				task.spawn(error("Failed to save the game: "..result))
			end
			task.wait(5)
			window:SetTitle("Save Instance")
			---env.saveinstance(game, fileName, SaveInstanceArgs)
		end)
	end

	return SaveInstance
end

-- TODO: Remove when open source
if gethsfuncs then
	_G.moduleData = {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
else
	return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end
end,
["Lib"] = function()
--[[
	Lib Module
	
	Container for functions and classes
]]

-- Common Locals
local Main,Lib,Apps,Settings -- Main Containers
local Explorer, Properties, ScriptViewer, Notebook -- Major Apps
local API,RMD,env,service,plr,create,createSimple -- Main Locals

local function initDeps(data)
	Main = data.Main
	Lib = data.Lib
	Apps = data.Apps
	Settings = data.Settings

	API = data.API
	RMD = data.RMD
	env = data.env
	service = data.service
	plr = data.plr
	create = data.create
	createSimple = data.createSimple
end

local function initAfterMain()
	Explorer = Apps.Explorer
	Properties = Apps.Properties
	ScriptViewer = Apps.ScriptViewer
	Notebook = Apps.Notebook
end

local function main()
	local Lib = {}
	Lib.GestureMode = (function()
-- Decide once when the movement crosses the threshold; never convert scrolling to drag.
local Mode={}
function Mode.choose(previous,elapsed,canDrag)
    return previous or (canDrag and elapsed>=0.45 and 'drag' or 'scroll')
end
return Mode

	end)()
	Lib.TouchGesture = (function()
-- Shared input ownership for GUI controls; no game data access.
local Gesture = {}
local function inside(gui, position)
    if not gui or not gui.Visible or not gui.Parent then return false end
    local p,s=gui.AbsolutePosition,gui.AbsoluteSize
    return position.X>=p.X and position.Y>=p.Y and position.X<p.X+s.X and position.Y<p.Y+s.Y
end
Gesture.inside=inside
function Gesture.new(threshold)
    local state={threshold=threshold or 12}
    function state:begin(input,x,y)
        if self.owner then return false end
        self.owner=input; self.x=x; self.y=y; self.moved=false
        return true
    end
    function state:move(input,x,y)
        if self.owner~=input then return false end
        local dx,dy=x-self.x,y-self.y
        if dx*dx+dy*dy>=self.threshold*self.threshold then self.moved=true end
        return true,self.moved
    end
    function state:finish(input,x,y,allowed)
        if not self:move(input,x,y) then return false end
        local tap=allowed and not self.moved
        self.owner=nil
        return true,tap
    end
    function state:cancel() self.owner=nil; self.moved=false end
    return state
end
function Gesture.bind(gui,uis,callbacks)
    local state=Gesture.new(callbacks.threshold or 12)
    local connections,active={},{}
    local context,startTime
    local function clean()
        state:cancel()
        for _,c in ipairs(active) do c:Disconnect() end
        table.clear(active)
    end
    local function cancel()
        if state.owner then clean(); if callbacks.cancel then callbacks.cancel(context) end end
    end
    connections[1]=gui.InputBegan:Connect(function(input)
        if input.UserInputType~=Enum.UserInputType.Touch or input.UserInputState~=Enum.UserInputState.Begin then return end
        local pos=input.Position
        if not inside(gui,pos) or state.owner then return end
        if callbacks.accept and not callbacks.accept(pos) then return end
        if not state:begin(input,pos.X,pos.Y) then return end
        context=callbacks.begin and callbacks.begin(input) or nil
        startTime=os.clock()
        active[1]=uis.InputChanged:Connect(function(changed)
            if changed~=state.owner then return end
            if changed.UserInputState==Enum.UserInputState.Cancel or not gui.Parent then cancel(); return end
            local p=changed.Position
            local owned,moved=state:move(changed,p.X,p.Y)
            if owned and moved and callbacks.pan then callbacks.pan(p.X-state.x,p.Y-state.y,context,changed,os.clock()-startTime) end
        end)
        active[2]=uis.InputEnded:Connect(function(ended)
            if ended~=state.owner then return end
            local p=ended.Position
            local valid=ended.UserInputState~=Enum.UserInputState.Cancel and inside(gui,p)
            local _,tap=state:finish(ended,p.X,p.Y,valid)
            clean()
            if ended.UserInputState==Enum.UserInputState.Cancel then
                if callbacks.cancel then callbacks.cancel(context) end
            elseif tap and callbacks.tap then callbacks.tap(ended,context,os.clock()-startTime) end
        end)
        active[3]=gui:GetPropertyChangedSignal('Visible'):Connect(function() if not gui.Visible then cancel() end end)
        active[4]=uis.WindowFocusReleased:Connect(cancel)
    end)
    local function disconnect()
        cancel()
        for _,c in ipairs(connections) do c:Disconnect() end
        table.clear(connections)
    end
    connections[2]=gui.Destroying:Connect(disconnect)
    return {Disconnect=disconnect}
end
return Gesture

	end)()

	local renderStepped = service.RunService.RenderStepped
	local signalWait = renderStepped.wait
	local PH = newproxy() -- Placeholder, must be replaced in constructor
	local SIGNAL = newproxy()

	-- Usually for classes that work with a Roblox Object
	local function initObj(props,mt)
		local type = type
		local function copy(t)
			local res = {}
			for i,v in pairs(t) do
				if v == SIGNAL then
					res[i] = Lib.Signal.new()
				elseif type(v) == "table" then
					res[i] = copy(v)
				else
					res[i] = v
				end
			end		
			return res
		end

		local newObj = copy(props)
		return setmetatable(newObj,mt)
	end

	local function getGuiMT(props,funcs)
		return {__index = function(self,ind) if not props[ind] then return funcs[ind] or self.Gui[ind] end end,
		__newindex = function(self,ind,val) if not props[ind] then self.Gui[ind] = val else rawset(self,ind,val) end end}
	end

	-- Functions

	Lib.FormatLuaString = (function()
		local string = string
		local gsub = string.gsub
		local format = string.format
		local char = string.char
		local cleanTable = {['"'] = '\\"', ['\\'] = '\\\\'}
		for i = 0,31 do
			cleanTable[char(i)] = "\\"..format("%03d",i)
		end
		for i = 127,255 do
			cleanTable[char(i)] = "\\"..format("%03d",i)
		end

		return function(str)
			return gsub(str,"[\"\\\0-\31\127-\255]",cleanTable)
		end
	end)()

	Lib.CheckMouseInGui = function(gui)
		if gui == nil then return false end
		local mouse = Main.Mouse
		local guiPosition = gui.AbsolutePosition
		local guiSize = gui.AbsoluteSize	

		return mouse.X >= guiPosition.X and mouse.X < guiPosition.X + guiSize.X and mouse.Y >= guiPosition.Y and mouse.Y < guiPosition.Y + guiSize.Y
	end

	Lib.IsShiftDown = function()
		return service.UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or service.UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
	end

	Lib.IsCtrlDown = function()
		return service.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or service.UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
	end

	Lib.CreateArrow = function(size,num,dir)
		local max = num
		local arrowFrame = createSimple("Frame",{
			BackgroundTransparency = 1,
			Name = "Arrow",
			Size = UDim2.new(0,size,0,size)
		})
		if dir == "up" then
			for i = 1,num do
				local newLine = createSimple("Frame",{
					BackgroundColor3 = Color3.new(220/255,220/255,220/255),
					BorderSizePixel = 0,
					Position = UDim2.new(0,math.floor(size/2)-(i-1),0,math.floor(size/2)+i-math.floor(max/2)-1),
					Size = UDim2.new(0,i+(i-1),0,1),
					Parent = arrowFrame
				})
			end
			return arrowFrame
		elseif dir == "down" then
			for i = 1,num do
				local newLine = createSimple("Frame",{
					BackgroundColor3 = Color3.new(220/255,220/255,220/255),
					BorderSizePixel = 0,
					Position = UDim2.new(0,math.floor(size/2)-(i-1),0,math.floor(size/2)-i+math.floor(max/2)+1),
					Size = UDim2.new(0,i+(i-1),0,1),
					Parent = arrowFrame
				})
			end
			return arrowFrame
		elseif dir == "left" then
			for i = 1,num do
				local newLine = createSimple("Frame",{
					BackgroundColor3 = Color3.new(220/255,220/255,220/255),
					BorderSizePixel = 0,
					Position = UDim2.new(0,math.floor(size/2)+i-math.floor(max/2)-1,0,math.floor(size/2)-(i-1)),
					Size = UDim2.new(0,1,0,i+(i-1)),
					Parent = arrowFrame
				})
			end
			return arrowFrame
		elseif dir == "right" then
			for i = 1,num do
				local newLine = createSimple("Frame",{
					BackgroundColor3 = Color3.new(220/255,220/255,220/255),
					BorderSizePixel = 0,
					Position = UDim2.new(0,math.floor(size/2)-i+math.floor(max/2)+1,0,math.floor(size/2)-(i-1)),
					Size = UDim2.new(0,1,0,i+(i-1)),
					Parent = arrowFrame
				})
			end
			return arrowFrame
		end
		error("r u ok")
	end

	Lib.ParseXML = (function()
		local func = function()
			-- Only exists to parse RMD
			-- from https://github.com/jonathanpoelen/xmlparser

			local string, print, pairs = string, print, pairs

			-- http://lua-users.org/wiki/StringTrim
			local trim = function(s)
				local from = s:match"^%s*()"
				return from > #s and "" or s:match(".*%S", from)
			end

			local gtchar = string.byte('>', 1)
			local slashchar = string.byte('/', 1)
			local D = string.byte('D', 1)
			local E = string.byte('E', 1)

			function parse(s, evalEntities)
				-- remove comments
				s = s:gsub('<!%-%-(.-)%-%->', '')

				local entities, tentities = {}

				if evalEntities then
					local pos = s:find('<[_%w]')
					if pos then
						s:sub(1, pos):gsub('<!ENTITY%s+([_%w]+)%s+(.)(.-)%2', function(name, q, entity)
							entities[#entities+1] = {name=name, value=entity}
						end)
						tentities = createEntityTable(entities)
						s = replaceEntities(s:sub(pos), tentities)
					end
				end

				local t, l = {}, {}

				local addtext = function(txt)
					txt = txt:match'^%s*(.*%S)' or ''
					if #txt ~= 0 then
						t[#t+1] = {text=txt}
					end		
				end

				s:gsub('<([?!/]?)([-:_%w]+)%s*(/?>?)([^<]*)', function(type, name, closed, txt)
					-- open
					if #type == 0 then
						local a = {}
						if #closed == 0 then
							local len = 0
							for all,aname,_,value,starttxt in string.gmatch(txt, "(.-([-_%w]+)%s*=%s*(.)(.-)%3%s*(/?>?))") do
								len = len + #all
								a[aname] = value
								if #starttxt ~= 0 then
									txt = txt:sub(len+1)
									closed = starttxt
									break
								end
							end
						end
						t[#t+1] = {tag=name, attrs=a, children={}}

						if closed:byte(1) ~= slashchar then
							l[#l+1] = t
							t = t[#t].children
						end

						addtext(txt)
						-- close
					elseif '/' == type then
						t = l[#l]
						l[#l] = nil

						addtext(txt)
						-- ENTITY
					elseif '!' == type then
						if E == name:byte(1) then
							txt:gsub('([_%w]+)%s+(.)(.-)%2', function(name, q, entity)
								entities[#entities+1] = {name=name, value=entity}
							end, 1)
						end
						-- elseif '?' == type then
						--	 print('?	' .. name .. ' // ' .. attrs .. '$$')
						-- elseif '-' == type then
						--	 print('comment	' .. name .. ' // ' .. attrs .. '$$')
						-- else
						--	 print('o	' .. #p .. ' // ' .. name .. ' // ' .. attrs .. '$$')
					end
				end)

				return {children=t, entities=entities, tentities=tentities}
			end

			function parseText(txt)
				return parse(txt)
			end

			function defaultEntityTable()
				return { quot='"', apos='\'', lt='<', gt='>', amp='&', tab='\t', nbsp=' ', }
			end

			function replaceEntities(s, entities)
				return s:gsub('&([^;]+);', entities)
			end

			function createEntityTable(docEntities, resultEntities)
				entities = resultEntities or defaultEntityTable()
				for _,e in pairs(docEntities) do
					e.value = replaceEntities(e.value, entities)
					entities[e.name] = e.value
				end
				return entities
			end

			return parseText
		end
		local newEnv = setmetatable({},{__index = getfenv()})
		setfenv(func,newEnv)
		return func()
	end)()

	Lib.FastWait = function(s)
		if not s then return signalWait(renderStepped) end
		local start = tick()
		while tick() - start < s do signalWait(renderStepped) end
	end

	Lib.ButtonAnim = function(button,data)
		local holding = false
		local disabled = false
		local mode = data and data.Mode or 1
		local control = {}

		if mode == 2 then
			local lerpTo = data.LerpTo or Color3.new(0,0,0)
			local delta = data.LerpDelta or 0.2
			control.StartColor = data.StartColor or button.BackgroundColor3
			control.PressColor = data.PressColor or control.StartColor:lerp(lerpTo,delta)
			control.HoverColor = data.HoverColor or control.StartColor:lerp(control.PressColor,0.6)
			control.OutlineColor = data.OutlineColor
		end

		button.InputBegan:Connect(function(input)
			if disabled then return end

			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				if not holding then
					if mode == 1 then
						button.BackgroundTransparency = 0.4
					elseif mode == 2 then
						button.BackgroundColor3 = control.HoverColor
					end
				end
			elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				holding = true
				if mode == 1 then
					button.BackgroundTransparency = 0
				elseif mode == 2 then
					button.BackgroundColor3 = control.PressColor
					if control.OutlineColor then button.BorderColor3 = control.PressColor end
				end
			end
		end)

		button.InputEnded:Connect(function(input)
			if disabled then return end

			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				if not holding then
					if mode == 1 then
						button.BackgroundTransparency = 1
					elseif mode == 2 then
						button.BackgroundColor3 = control.StartColor
					end
				end
			elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				holding = false
				if mode == 1 then
					button.BackgroundTransparency = Lib.CheckMouseInGui(button) and 0.4 or 1
				elseif mode == 2 then
					button.BackgroundColor3 = Lib.CheckMouseInGui(button) and control.HoverColor or control.StartColor
					if control.OutlineColor then button.BorderColor3 = control.OutlineColor end
				end
			end
		end)

		control.Disable = function()
			disabled = true
			holding = false

			if mode == 1 then
				button.BackgroundTransparency = 1
			elseif mode == 2 then
				button.BackgroundColor3 = control.StartColor
			end
		end

		control.Enable = function()
			disabled = false
		end

		return control
	end

	Lib.FindAndRemove = function(t,item)
		local pos = table.find(t,item)
		if pos then table.remove(t,pos) end
	end

	Lib.AttachTo = function(obj,data)
		local target,posOffX,posOffY,sizeOffX,sizeOffY,resize,con
		local disabled = false

		local function update()
			if not obj or not target then return end

			local targetPos = target.AbsolutePosition
			local targetSize = target.AbsoluteSize
			obj.Position = UDim2.new(0,targetPos.X + posOffX,0,targetPos.Y + posOffY)
			if resize then obj.Size = UDim2.new(0,targetSize.X + sizeOffX,0,targetSize.Y + sizeOffY) end
		end

		local function setup(o,data)
			obj = o
			data = data or {}
			target = data.Target
			posOffX = data.PosOffX or 0
			posOffY = data.PosOffY or 0
			sizeOffX = data.SizeOffX or 0
			sizeOffY = data.SizeOffY or 0
			resize = data.Resize or false

			if con then con:Disconnect() con = nil end
			if target then
				con = target.Changed:Connect(function(prop)
					if not disabled and prop == "AbsolutePosition" or prop == "AbsoluteSize" then
						update()
					end
				end)
			end

			update()
		end
		setup(obj,data)

		return {
			SetData = function(obj,data)
				setup(obj,data)
			end,
			Enable = function()
				disabled = false
				update()
			end,
			Disable = function()
				disabled = true
			end,
			Destroy = function()
				con:Disconnect()
				con = nil
			end,
		}
	end

	Lib.ProtectedGuis = {}

	Lib.ShowGui = Main.SecureGui

	Lib.ColorToBytes = function(col)
		local round = math.round
		return string.format("%d, %d, %d",round(col.r*255),round(col.g*255),round(col.b*255))
	end

	Lib.ReadFile = function(filename)
		if not env.readfile then return end

		local s,contents = pcall(env.readfile,filename)
		if s and contents then return contents end
	end

	Lib.DeferFunc = function(f,...)
		signalWait(renderStepped)
		return f(...)
	end

	Lib.LoadCustomAsset = function(filepath)
		if not env.getcustomasset or not env.isfile or not env.isfile(filepath) then return end

		return env.getcustomasset(filepath)
	end

	Lib.FetchCustomAsset = function(url,filepath)
		if not env.writefile then return end

		local s,data = pcall(oldgame.HttpGet,game,url)
		if not s then return end

		env.writefile(filepath,data)
		return Lib.LoadCustomAsset(filepath)
	end
	
	local currentfilename, currentextension, currentclickhandler
	currentclickhandler = function() end
	Lib.SaveAsPrompt = function(filename, codeToSave, ext)		
		local win = ScriptViewer.SaveAsWindow
		if not win then
			win = Lib.Window.new()
			win.Alignable = false
			win.Resizable = false
			win:SetTitle("Save As")
			win:SetSize(300,95)

			local saveButton = Lib.Button.new()
			local nameLabel = Lib.Label.new()
			Main.BindUIText(nameLabel,"Name")
			nameLabel.Position = UDim2.new(0,30,0,10)
			nameLabel.Size = UDim2.new(0,40,0,20)
			win:Add(nameLabel)

			local nameBox = Lib.ViewportTextBox.new()
			nameBox.Position = UDim2.new(0,75,0,10)
			nameBox.Size = UDim2.new(0,220,0,20)
			win:Add(nameBox,"NameBox")

			--nameBox.TextBox.Text = filename or ""

			nameBox.TextBox:GetPropertyChangedSignal("Text"):Connect(function()
				saveButton:SetDisabled(#nameBox:GetText() == 0)
			end)

			local errorLabel = Lib.Label.new()
			errorLabel.Text = ""
			errorLabel.Position = UDim2.new(0,5,1,-45)
			errorLabel.Size = UDim2.new(1,-10,0,20)
			errorLabel.TextColor3 = Settings.Theme.Important
			win.ErrorLabel = errorLabel
			win:Add(errorLabel,"Error")

			local cancelButton = Lib.Button.new()
			cancelButton.AnchorPoint = Vector2.new(1,1)
			Main.BindUIText(cancelButton,"Cancel")
			cancelButton.Position = UDim2.new(1,-5,1,-5)
			cancelButton.Size = UDim2.new(0.5,-10,0,20)
			cancelButton.OnClick:Connect(function()
				win:Close()
			end)
			win:Add(cancelButton)

			Main.BindUIText(saveButton,"Save")
			saveButton.AnchorPoint = Vector2.new(0,1)
			saveButton.Position = UDim2.new(0,5,1,-5)
			saveButton.Size = UDim2.new(0.5,-5,0,20)
			saveButton.OnClick:Connect(function()
				currentclickhandler()
			end)

			win:Add(saveButton,"SaveButton")

			ScriptViewer.SaveAsWindow = win
		end

		currentclickhandler = function()
			if type(codeToSave) == "string" then
				filename = (win.Elements.NameBox.TextBox.Text ~= "" and win.Elements.NameBox.TextBox.Text) or filename
				currentextension = ext or filename:match("%.([^%.]+)$") or "txt"
				filename = filename:gsub("%.[^.]+$", "") .. "." .. currentextension

				local codeText = codeToSave or ""
				if env.writefile then
					local s, msg = pcall(env.writefile, filename, codeText)
					if not s then
						win.Elements.Error.Text = "Error: " .. msg
						task.spawn(error, msg)
						task.wait(1)
					end
				else
					win.Elements.Error.Text = "Your executor does not support 'writefile'"
					task.wait(1)
				end
			elseif type(codeToSave) == "function" then
				filename = (win.Elements.NameBox.TextBox.Text ~= "" and win.Elements.NameBox.TextBox.Text) or filename
				currentextension = ext or filename:match("%.([^%.]+)$") or "txt"
				filename = filename:gsub("%.[^.]+$", "") .. "." .. currentextension

				local s, msg = pcall(codeToSave,filename) -- callback
				if not s then
					win.Elements.Error.Text = "Error: " .. msg
					task.spawn(error, msg)
					Lib.FastWait(1)
				end
			end
			win:Close()
		end

		win:SetTitle("Save As")
		win.Elements.Error.Text = ""
		win.Elements.NameBox:SetText(filename or "")
		
		win.Elements.SaveButton:SetDisabled(win.Elements.NameBox:GetText() == 0)
		
		win:Show()
	end

	-- Classes

	Lib.Signal = (function()
		local funcs = {}

		local disconnect = function(con)
			local pos = table.find(con.Signal.Connections,con)
			if pos then table.remove(con.Signal.Connections,pos) end
		end

		funcs.Connect = function(self,func)
			if type(func) ~= "function" then error("Attempt to connect a non-function") end		
			local con = {
				Signal = self,
				Func = func,
				Disconnect = disconnect
			}
			self.Connections[#self.Connections+1] = con
			return con
		end

		funcs.Fire = function(self,...)
			for i,v in next,self.Connections do
				xpcall(coroutine.wrap(v.Func),function(e) warn(e.."\n"..debug.traceback()) end,...)
			end
		end

		local mt = {
			__index = funcs,
			__tostring = function(self)
				return "Signal: " .. tostring(#self.Connections) .. " Connections"
			end
		}

		local function new()
			local obj = {}
			obj.Connections = {}

			return setmetatable(obj,mt)
		end

		return {new = new}
	end)()

	Lib.Set = (function()
		local funcs = {}

		funcs.Add = function(self,obj)
			if self.Map[obj] then return end

			local list = self.List
			list[#list+1] = obj
			self.Map[obj] = true
			self.Changed:Fire()
		end

		funcs.AddTable = function(self,t)
			local changed
			local list,map = self.List,self.Map
			for i = 1,#t do
				local elem = t[i]
				if not map[elem] then
					list[#list+1] = elem
					map[elem] = true
					changed = true
				end
			end
			if changed then self.Changed:Fire() end
		end

		funcs.Remove = function(self,obj)
			if not self.Map[obj] then return end

			local list = self.List
			local pos = table.find(list,obj)
			if pos then table.remove(list,pos) end
			self.Map[obj] = nil
			self.Changed:Fire()
		end

		funcs.RemoveTable = function(self,t)
			local changed
			local list,map = self.List,self.Map
			local removeSet = {}
			for i = 1,#t do
				local elem = t[i]
				map[elem] = nil
				removeSet[elem] = true
			end

			for i = #list,1,-1 do
				local elem = list[i]
				if removeSet[elem] then
					table.remove(list,i)
					changed = true
				end
			end
			if changed then self.Changed:Fire() end
		end

		funcs.Set = function(self,obj)
			if #self.List == 1 and self.List[1] == obj then return end

			self.List = {obj}
			self.Map = {[obj] = true}
			self.Changed:Fire()
		end

		funcs.SetTable = function(self,t)
			local newList,newMap = {},{}
			self.List,self.Map = newList,newMap
			table.move(t,1,#t,1,newList)
			for i = 1,#t do
				newMap[t[i]] = true
			end
			self.Changed:Fire()
		end

		funcs.Clear = function(self)
			if #self.List == 0 then return end
			self.List = {}
			self.Map = {}
			self.Changed:Fire()
		end

		local mt = {__index = funcs}

		local function new()
			local obj = setmetatable({
				List = {},
				Map = {},
				Changed = Lib.Signal.new()
			},mt)

			return obj
		end

		return {new = new}
	end)()
	
	Lib.IconMap = (function()
		local funcs = {}
		local IconList = {
			Old = {
				MapId = 483448923,
				IconSize = 16,
				Witdh = 16,
				Height = 16,
				Icons = {
					["Accessory"] = 32;
					["Accoutrement"] = 32;
					["AdService"] = 73;
					["Animation"] = 60;
					["AnimationController"] = 60;
					["AnimationTrack"] = 60;
					["Animator"] = 60;
					["ArcHandles"] = 56;
					["AssetService"] = 72;
					["Attachment"] = 34;
					["Backpack"] = 20;
					["BadgeService"] = 75;
					["BallSocketConstraint"] = 89;
					["BillboardGui"] = 64;
					["BinaryStringValue"] = 4;
					["BindableEvent"] = 67;
					["BindableFunction"] = 66;
					["BlockMesh"] = 8;
					["BloomEffect"] = 90;
					["BlurEffect"] = 90;
					["BodyAngularVelocity"] = 14;
					["BodyForce"] = 14;
					["BodyGyro"] = 14;
					["BodyPosition"] = 14;
					["BodyThrust"] = 14;
					["BodyVelocity"] = 14;
					["BoolValue"] = 4;
					["BoxHandleAdornment"] = 54;
					["BrickColorValue"] = 4;
					["Camera"] = 5;
					["CFrameValue"] = 4;
					["CharacterMesh"] = 60;
					["Chat"] = 33;
					["ClickDetector"] = 41;
					["CollectionService"] = 30;
					["Color3Value"] = 4;
					["ColorCorrectionEffect"] = 90;
					["ConeHandleAdornment"] = 54;
					["Configuration"] = 58;
					["ContentProvider"] = 72;
					["ContextActionService"] = 41;
					["CoreGui"] = 46;
					["CoreScript"] = 18;
					["CornerWedgePart"] = 1;
					["CustomEvent"] = 4;
					["CustomEventReceiver"] = 4;
					["CylinderHandleAdornment"] = 54;
					["CylinderMesh"] = 8;
					["CylindricalConstraint"] = 89;
					["Debris"] = 30;
					["Decal"] = 7;
					["Dialog"] = 62;
					["DialogChoice"] = 63;
					["DoubleConstrainedValue"] = 4;
					["Explosion"] = 36;
					["FileMesh"] = 8;
					["Fire"] = 61;
					["Flag"] = 38;
					["FlagStand"] = 39;
					["FloorWire"] = 4;
					["Folder"] = 70;
					["ForceField"] = 37;
					["Frame"] = 48;
					["GamePassService"] = 19;
					["Glue"] = 34;
					["GuiButton"] = 52;
					["GuiMain"] = 47;
					["GuiService"] = 47;
					["Handles"] = 53;
					["HapticService"] = 84;
					["Hat"] = 45;
					["HingeConstraint"] = 89;
					["Hint"] = 33;
					["HopperBin"] = 22;
					["HttpService"] = 76;
					["Humanoid"] = 9;
					["ImageButton"] = 52;
					["ImageLabel"] = 49;
					["InsertService"] = 72;
					["IntConstrainedValue"] = 4;
					["IntValue"] = 4;
					["JointInstance"] = 34;
					["JointsService"] = 34;
					["Keyframe"] = 60;
					["KeyframeSequence"] = 60;
					["KeyframeSequenceProvider"] = 60;
					["Lighting"] = 13;
					["LineHandleAdornment"] = 54;
					["LocalScript"] = 18;
					["LogService"] = 87;
					["MarketplaceService"] = 46;
					["Message"] = 33;
					["Model"] = 2;
					["ModuleScript"] = 71;
					["Motor"] = 34;
					["Motor6D"] = 34;
					["MoveToConstraint"] = 89;
					["NegateOperation"] = 78;
					["NetworkClient"] = 16;
					["NetworkReplicator"] = 29;
					["NetworkServer"] = 15;
					["NumberValue"] = 4;
					["ObjectValue"] = 4;
					["Pants"] = 44;
					["ParallelRampPart"] = 1;
					["Part"] = 1;
					["ParticleEmitter"] = 69;
					["PartPairLasso"] = 57;
					["PathfindingService"] = 37;
					["Platform"] = 35;
					["Player"] = 12;
					["PlayerGui"] = 46;
					["Players"] = 21;
					["PlayerScripts"] = 82;
					["PointLight"] = 13;
					["PointsService"] = 83;
					["Pose"] = 60;
					["PrismaticConstraint"] = 89;
					["PrismPart"] = 1;
					["PyramidPart"] = 1;
					["RayValue"] = 4;
					["ReflectionMetadata"] = 86;
					["ReflectionMetadataCallbacks"] = 86;
					["ReflectionMetadataClass"] = 86;
					["ReflectionMetadataClasses"] = 86;
					["ReflectionMetadataEnum"] = 86;
					["ReflectionMetadataEnumItem"] = 86;
					["ReflectionMetadataEnums"] = 86;
					["ReflectionMetadataEvents"] = 86;
					["ReflectionMetadataFunctions"] = 86;
					["ReflectionMetadataMember"] = 86;
					["ReflectionMetadataProperties"] = 86;
					["ReflectionMetadataYieldFunctions"] = 86;
					["RemoteEvent"] = 80;
					["RemoteFunction"] = 79;
					["ReplicatedFirst"] = 72;
					["ReplicatedStorage"] = 72;
					["RightAngleRampPart"] = 1;
					["RocketPropulsion"] = 14;
					["RodConstraint"] = 89;
					["RopeConstraint"] = 89;
					["Rotate"] = 34;
					["RotateP"] = 34;
					["RotateV"] = 34;
					["RunService"] = 66;
					["ScreenGui"] = 47;
					["Script"] = 6;
					["ScrollingFrame"] = 48;
					["Seat"] = 35;
					["Selection"] = 55;
					["SelectionBox"] = 54;
					["SelectionPartLasso"] = 57;
					["SelectionPointLasso"] = 57;
					["SelectionSphere"] = 54;
					["ServerScriptService"] = 0;
					["ServerStorage"] = 74;
					["Shirt"] = 43;
					["ShirtGraphic"] = 40;
					["SkateboardPlatform"] = 35;
					["Sky"] = 28;
					["SlidingBallConstraint"] = 89;
					["Smoke"] = 59;
					["Snap"] = 34;
					["Sound"] = 11;
					["SoundService"] = 31;
					["Sparkles"] = 42;
					["SpawnLocation"] = 25;
					["SpecialMesh"] = 8;
					["SphereHandleAdornment"] = 54;
					["SpotLight"] = 13;
					["SpringConstraint"] = 89;
					["StarterCharacterScripts"] = 82;
					["StarterGear"] = 20;
					["StarterGui"] = 46;
					["StarterPack"] = 20;
					["StarterPlayer"] = 88;
					["StarterPlayerScripts"] = 82;
					["Status"] = 2;
					["StringValue"] = 4;
					["SunRaysEffect"] = 90;
					["SurfaceGui"] = 64;
					["SurfaceLight"] = 13;
					["SurfaceSelection"] = 55;
					["Team"] = 24;
					["Teams"] = 23;
					["TeleportService"] = 81;
					["Terrain"] = 65;
					["TerrainRegion"] = 65;
					["TestService"] = 68;
					["TextBox"] = 51;
					["TextButton"] = 51;
					["TextLabel"] = 50;
					["Texture"] = 10;
					["TextureTrail"] = 4;
					["Tool"] = 17;
					["TouchTransmitter"] = 37;
					["TrussPart"] = 1;
					["UnionOperation"] = 77;
					["UserInputService"] = 84;
					["Vector3Value"] = 4;
					["VehicleSeat"] = 35;
					["VelocityMotor"] = 34;
					["WedgePart"] = 1;
					["Weld"] = 34;
					["Workspace"] = 19;

				}
			},
			Vanilla3 = {
				MapId = (114851699900089),
				IconSize = 32,
				Witdh = 25,
				Height = 25,
				Icons = {
					Accessory = 1,
					Accoutrement = 2,
					Actor = 3,
					AdGui = 4,
					AdPortal = 5,
					AdService = 6,
					AdvancedDragger = 7,
					AirController = 8,
					AlignOrientation = 9,
					AlignPosition = 10,
					AnalysticsService = 11,
					AnalysticsSettings = 12,
					AnalyticsService = 13,
					AngularVelocity = 14,
					Animation = 15,
					AnimationClip = 16,
					AnimationClipProvider = 17,
					AnimationController = 18,
					AnimationFromVideoCreatorService = 19,
					AnimationFromVideoCreatorStudioService = 20,
					AnimationRigData = 21,
					AnimationStreamTrack = 22,
					AnimationTrack = 23,
					Animator = 24,
					AppStorageService = 25,
					AppUpdateService = 26,
					ArcHandles = 27,
					AssetCounterService = 28,
					AssetDeliveryProxy = 29,
					AssetImportService = 30,
					AssetImportSession = 31,
					AssetManagerService = 32,
					AssetService = 33,
					AssetSoundEffect = 34,
					Atmosphere = 35,
					Attachment = 36,
					AvatarEditorService = 37,
					AvatarImportService = 38,
					Backpack = 39,
					BackpackItem = 40,
					BadgeService = 41,
					BallSocketConstraint = 42,
					BasePart = 43,
					BasePlayerGui = 44,
					BaseScript = 45,
					BaseWrap = 46,
					Beam = 47,
					BevelMesh = 48,
					BillboardGui = 49,
					BinaryStringValue = 50,
					BindableEvent = 51,
					BindableFunction = 52,
					BlockMesh = 53,
					BloomEffect = 54,
					BlurEffect = 55,
					BodyAngularVelocity = 56,
					BodyColors = 57,
					BodyForce = 58,
					BodyGyro = 59,
					BodyMover = 60,
					BodyPosition = 61,
					BodyThrust = 62,
					BodyVelocity = 63,
					Bone = 64,
					BoolValue = 65,
					BoxHandleAdornment = 66,
					Breakpoint = 67,
					BreakpointManager = 68,
					BrickColorValue = 69,
					BrowserService = 70,
					BubbleChatConfiguration = 71,
					BulkImportService = 72,
					CacheableContentProvider = 73,
					CalloutService = 74,
					Camera = 75,
					CanvasGroup = 76,
					CatalogPages = 77,
					CFrameValue = 78,
					ChangeHistoryService = 79,
					ChannelSelectorSoundEffect = 80,
					CharacterAppearance = 81,
					CharacterMesh = 82,
					Chat = 83,
					ChatInputBarConfiguration = 84,
					ChatWindowConfiguration = 85,
					ChorusSoundEffect = 86,
					ClickDetector = 87,
					ClientReplicator = 88,
					ClimbController = 89,
					Clothing = 90,
					Clouds = 91,
					ClusterPacketCache = 92,
					CollectionService = 93,
					Color3Value = 94,
					ColorCorrectionEffect = 95,
					CommandInstance = 96,
					CommandService = 97,
					CompressorSoundEffect = 98,
					ConeHandleAdornment = 99,
					Configuration = 100,
					ConfigureServerService = 101,
					Constraint = 102,
					ContentProvider = 103,
					ContextActionService = 104,
					Controller = 105,
					ControllerBase = 106,
					ControllerManager = 107,
					ControllerService = 108,
					CookiesService = 109,
					CoreGui = 110,
					CorePackages = 111,
					CoreScript = 112,
					CoreScriptSyncService = 113,
					CornerWedgePart = 114,
					CrossDMScriptChangeListener = 115,
					CSGDictionaryService = 116,
					CurveAnimation = 117,
					CustomEvent = 118,
					CustomEventReceiver = 119,
					CustomSoundEffect = 120,
					CylinderHandleAdornment = 121,
					CylinderMesh = 122,
					CylindricalConstraint = 123,
					DataModel = 124,
					DataModelMesh = 125,
					DataModelPatchService = 126,
					DataModelSession = 127,
					DataStore = 128,
					DataStoreIncrementOptions = 129,
					DataStoreInfo = 130,
					DataStoreKey = 131,
					DataStoreKeyInfo = 132,
					DataStoreKeyPages = 133,
					DataStoreListingPages = 134,
					DataStoreObjectVersionInfo = 135,
					DataStoreOptions = 136,
					DataStorePages = 137,
					DataStoreService = 138,
					DataStoreSetOptions = 139,
					DataStoreVersionPages = 140,
					Debris = 141,
					DebuggablePluginWatcher = 142,
					DebuggerBreakpoint = 143,
					DebuggerConnection = 144,
					DebuggerConnectionManager = 145,
					DebuggerLuaResponse = 146,
					DebuggerManager = 147,
					DebuggerUIService = 148,
					DebuggerVariable = 149,
					DebuggerWatch = 150,
					DebugSettings = 151,
					Decal = 152,
					DepthOfFieldEffect = 153,
					DeviceIdService = 154,
					Dialog = 155,
					DialogChoice = 156,
					DistortionSoundEffect = 157,
					DockWidgetPluginGui = 158,
					DoubleConstrainedValue = 159,
					DraftsService = 160,
					Dragger = 161,
					DraggerService = 162,
					DynamicRotate = 163,
					EchoSoundEffect = 164,
					EmotesPages = 165,
					EqualizerSoundEffect = 166,
					EulerRotationCurve = 167,
					EventIngestService = 168,
					Explosion = 169,
					FaceAnimatorService = 170,
					FaceControls = 171,
					FaceInstance = 172,
					FacialAnimationRecordingService = 173,
					FacialAnimationStreamingService = 174,
					Feature = 175,
					File = 176,
					FileMesh = 177,
					Fire = 178,
					Flag = 179,
					FlagStand = 180,
					FlagStandService = 181,
					FlangeSoundEffect = 182,
					FloatCurve = 183,
					FloorWire = 184,
					FlyweightService = 185,
					Folder = 186,
					ForceField = 187,
					FormFactorPart = 188,
					Frame = 189,
					FriendPages = 190,
					FriendService = 191,
					FunctionalTest = 192,
					GamepadService = 193,
					GamePassService = 194,
					GameSettings = 195,
					GenericSettings = 196,
					Geometry = 197,
					GetTextBoundsParams = 198,
					GlobalDataStore = 199,
					GlobalSettings = 200,
					Glue = 201,
					GoogleAnalyticsConfiguration = 202,
					GroundController = 203,
					GroupService = 204,
					GuiBase = 205,
					GuiBase2d = 206,
					GuiBase3d = 207,
					GuiButton = 208,
					GuidRegistryService = 209,
					GuiLabel = 210,
					GuiMain = 211,
					GuiObject = 212,
					GuiService = 213,
					HandleAdornment = 214,
					Handles = 215,
					HandlesBase = 216,
					HapticService = 217,
					Hat = 218,
					HeightmapImporterService = 219,
					HiddenSurfaceRemovalAsset = 220,
					Highlight = 221,
					HingeConstraint = 222,
					Hint = 223,
					Hole = 224,
					Hopper = 225,
					HopperBin = 226,
					HSRDataContentProvider = 227,
					HttpRbxApiService = 228,
					HttpRequest = 229,
					HttpService = 230,
					Humanoid = 231,
					HumanoidController = 232,
					HumanoidDescription = 233,
					IKControl = 234,
					ILegacyStudioBridge = 235,
					ImageButton = 236,
					ImageHandleAdornment = 237,
					ImageLabel = 238,
					ImporterAnimationSettings = 239,
					ImporterBaseSettings = 240,
					ImporterFacsSettings = 241,
					ImporterGroupSettings = 242,
					ImporterJointSettings = 243,
					ImporterMaterialSettings = 244,
					ImporterMeshSettings = 245,
					ImporterRootSettings = 246,
					IncrementalPatchBuilder = 247,
					InputObject = 248,
					InsertService = 249,
					Instance = 250,
					InstanceAdornment = 251,
					IntConstrainedValue = 252,
					IntValue = 253,
					InventoryPages = 254,
					IXPService = 255,
					JointInstance = 256,
					JointsService = 257,
					KeyboardService = 258,
					Keyframe = 259,
					KeyframeMarker = 260,
					KeyframeSequence = 261,
					KeyframeSequenceProvider = 262,
					LanguageService = 263,
					LayerCollector = 264,
					LegacyStudioBridge = 265,
					Light = 266,
					Lighting = 267,
					LinearVelocity = 268,
					LineForce = 269,
					LineHandleAdornment = 270,
					LocalDebuggerConnection = 271,
					LocalizationService = 272,
					LocalizationTable = 273,
					LocalScript = 274,
					LocalStorageService = 275,
					LodDataEntity = 276,
					LodDataService = 277,
					LoginService = 278,
					LogService = 279,
					LSPFileSyncService = 280,
					LuaSettings = 281,
					LuaSourceContainer = 282,
					LuauScriptAnalyzerService = 283,
					LuaWebService = 284,
					ManualGlue = 285,
					ManualSurfaceJointInstance = 286,
					ManualWeld = 287,
					MarkerCurve = 288,
					MarketplaceService = 289,
					MaterialService = 290,
					MaterialVariant = 291,
					MemoryStoreQueue = 292,
					MemoryStoreService = 293,
					MemoryStoreSortedMap = 294,
					MemStorageConnection = 295,
					MemStorageService = 296,
					MeshContentProvider = 297,
					MeshPart = 298,
					Message = 299,
					MessageBusConnection = 300,
					MessageBusService = 301,
					MessagingService = 302,
					MetaBreakpoint = 303,
					MetaBreakpointContext = 304,
					MetaBreakpointManager = 305,
					Model = 306,
					ModuleScript = 307,
					Motor = 308,
					Motor6D = 309,
					MotorFeature = 310,
					Mouse = 311,
					MouseService = 312,
					MultipleDocumentInterfaceInstance = 313,
					NegateOperation = 314,
					NetworkClient = 315,
					NetworkMarker = 316,
					NetworkPeer = 317,
					NetworkReplicator = 318,
					NetworkServer = 319,
					NetworkSettings = 320,
					NoCollisionConstraint = 321,
					NonReplicatedCSGDictionaryService = 322,
					NotificationService = 323,
					NumberPose = 324,
					NumberValue = 325,
					ObjectValue = 326,
					OrderedDataStore = 327,
					OutfitPages = 328,
					PackageLink = 329,
					PackageService = 330,
					PackageUIService = 331,
					Pages = 332,
					Pants = 333,
					ParabolaAdornment = 334,
					Part = 335,
					PartAdornment = 336,
					ParticleEmitter = 337,
					PartOperation = 338,
					PartOperationAsset = 339,
					PatchMapping = 340,
					Path = 341,
					PathfindingLink = 342,
					PathfindingModifier = 343,
					PathfindingService = 344,
					PausedState = 345,
					PausedStateBreakpoint = 346,
					PausedStateException = 347,
					PermissionsService = 348,
					PhysicsService = 349,
					PhysicsSettings = 350,
					PitchShiftSoundEffect = 351,
					Plane = 352,
					PlaneConstraint = 353,
					Platform = 354,
					Player = 355,
					PlayerEmulatorService = 356,
					PlayerGui = 357,
					PlayerMouse = 358,
					Players = 359,
					PlayerScripts = 360,
					Plugin = 361,
					PluginAction = 362,
					PluginDebugService = 363,
					PluginDragEvent = 364,
					PluginGui = 365,
					PluginGuiService = 366,
					PluginManagementService = 367,
					PluginManager = 368,
					PluginManagerInterface = 369,
					PluginMenu = 370,
					PluginMouse = 371,
					PluginPolicyService = 372,
					PluginToolbar = 373,
					PluginToolbarButton = 374,
					PointLight = 375,
					PointsService = 376,
					PolicyService = 377,
					Pose = 378,
					PoseBase = 379,
					PostEffect = 380,
					PrismaticConstraint = 381,
					ProcessInstancePhysicsService = 382,
					ProximityPrompt = 383,
					ProximityPromptService = 384,
					PublishService = 385,
					PVAdornment = 386,
					PVInstance = 387,
					QWidgetPluginGui = 388,
					RayValue = 389,
					RbxAnalyticsService = 390,
					ReflectionMetadata = 391,
					ReflectionMetadataCallbacks = 392,
					ReflectionMetadataClass = 393,
					ReflectionMetadataClasses = 394,
					ReflectionMetadataEnum = 395,
					ReflectionMetadataEnumItem = 396,
					ReflectionMetadataEnums = 397,
					ReflectionMetadataEvents = 398,
					ReflectionMetadataFunctions = 399,
					ReflectionMetadataItem = 400,
					ReflectionMetadataMember = 401,
					ReflectionMetadataProperties = 402,
					ReflectionMetadataYieldFunctions = 403,
					RemoteDebuggerServer = 404,
					RemoteEvent = 405,
					RemoteFunction = 406,
					RenderingTest = 407,
					RenderSettings = 408,
					ReplicatedFirst = 409,
					ReplicatedStorage = 410,
					ReverbSoundEffect = 411,
					RigidConstraint = 412,
					RobloxPluginGuiService = 413,
					RobloxReplicatedStorage = 414,
					RocketPropulsion = 415,
					RodConstraint = 416,
					RopeConstraint = 417,
					Rotate = 418,
					RotateP = 419,
					RotateV = 420,
					RotationCurve = 421,
					RtMessagingService = 422,
					RunningAverageItemDouble = 423,
					RunningAverageItemInt = 424,
					RunningAverageTimeIntervalItem = 425,
					RunService = 426,
					RuntimeScriptService = 427,
					ScreenGui = 428,
					ScreenshotHud = 429,
					Script = 430,
					ScriptChangeService = 431,
					ScriptCloneWatcher = 432,
					ScriptCloneWatcherHelper = 433,
					ScriptContext = 434,
					ScriptDebugger = 435,
					ScriptDocument = 436,
					ScriptEditorService = 437,
					ScriptRegistrationService = 438,
					ScriptService = 439,
					ScrollingFrame = 440,
					Seat = 441,
					Selection = 442,
					SelectionBox = 443,
					SelectionLasso = 444,
					SelectionPartLasso = 445,
					SelectionPointLasso = 446,
					SelectionSphere = 447,
					ServerReplicator = 448,
					ServerScriptService = 449,
					ServerStorage = 450,
					ServiceProvider = 451,
					SessionService = 452,
					Shirt = 453,
					ShirtGraphic = 454,
					SkateboardController = 455,
					SkateboardPlatform = 456,
					Skin = 457,
					Sky = 458,
					SlidingBallConstraint = 459,
					Smoke = 460,
					Snap = 461,
					SnippetService = 462,
					SocialService = 463,
					SolidModelContentProvider = 464,
					Sound = 465,
					SoundEffect = 466,
					SoundGroup = 467,
					SoundService = 468,
					Sparkles = 469,
					SpawnerService = 470,
					SpawnLocation = 471,
					Speaker = 472,
					SpecialMesh = 473,
					SphereHandleAdornment = 474,
					SpotLight = 475,
					SpringConstraint = 476,
					StackFrame = 477,
					StandalonePluginScripts = 478,
					StandardPages = 479,
					StarterCharacterScripts = 480,
					StarterGear = 481,
					StarterGui = 482,
					StarterPack = 483,
					StarterPlayer = 484,
					StarterPlayerScripts = 485,
					Stats = 486,
					StatsItem = 487,
					Status = 488,
					StopWatchReporter = 489,
					StringValue = 490,
					Studio = 491,
					StudioAssetService = 492,
					StudioData = 493,
					StudioDeviceEmulatorService = 494,
					StudioHighDpiService = 495,
					StudioPublishService = 496,
					StudioScriptDebugEventListener = 497,
					StudioService = 498,
					StudioTheme = 499,
					SunRaysEffect = 500,
					SurfaceAppearance = 501,
					SurfaceGui = 502,
					SurfaceGuiBase = 503,
					SurfaceLight = 504,
					SurfaceSelection = 505,
					SwimController = 506,
					TaskScheduler = 507,
					Team = 508,
					TeamCreateService = 509,
					Teams = 510,
					TeleportAsyncResult = 511,
					TeleportOptions = 512,
					TeleportService = 513,
					TemporaryCageMeshProvider = 514,
					TemporaryScriptService = 515,
					Terrain = 516,
					TerrainDetail = 517,
					TerrainRegion = 518,
					TestService = 519,
					TextBox = 520,
					TextBoxService = 521,
					TextButton = 522,
					TextChannel = 523,
					TextChatCommand = 524,
					TextChatConfigurations = 525,
					TextChatMessage = 526,
					TextChatMessageProperties = 527,
					TextChatService = 528,
					TextFilterResult = 529,
					TextLabel = 530,
					TextService = 531,
					TextSource = 532,
					Texture = 533,
					ThirdPartyUserService = 534,
					ThreadState = 535,
					TimerService = 536,
					ToastNotificationService = 537,
					Tool = 538,
					ToolboxService = 539,
					Torque = 540,
					TorsionSpringConstraint = 541,
					TotalCountTimeIntervalItem = 542,
					TouchInputService = 543,
					TouchTransmitter = 544,
					TracerService = 545,
					TrackerStreamAnimation = 546,
					Trail = 547,
					Translator = 548,
					TremoloSoundEffect = 549,
					TriangleMeshPart = 550,
					TrussPart = 551,
					Tween = 552,
					TweenBase = 553,
					TweenService = 554,
					UGCValidationService = 555,
					UIAspectRatioConstraint = 556,
					UIBase = 557,
					UIComponent = 558,
					UIConstraint = 559,
					UICorner = 560,
					UIGradient = 561,
					UIGridLayout = 562,
					UIGridStyleLayout = 563,
					UILayout = 564,
					UIListLayout = 565,
					UIPadding = 566,
					UIPageLayout = 567,
					UIScale = 568,
					UISizeConstraint = 569,
					UIStroke = 570,
					UITableLayout = 571,
					UITextSizeConstraint = 572,
					UnionOperation = 573,
					UniversalConstraint = 574,
					UnvalidatedAssetService = 575,
					UserGameSettings = 576,
					UserInputService = 577,
					UserService = 578,
					UserSettings = 579,
					UserStorageService = 580,
					ValueBase = 581,
					Vector3Curve = 582,
					Vector3Value = 583,
					VectorForce = 584,
					VehicleController = 585,
					VehicleSeat = 586,
					VelocityMotor = 587,
					VersionControlService = 588,
					VideoCaptureService = 589,
					VideoFrame = 590,
					ViewportFrame = 591,
					VirtualInputManager = 592,
					VirtualUser = 593,
					VisibilityService = 594,
					Visit = 595,
					VoiceChannel = 596,
					VoiceChatInternal = 597,
					VoiceChatService = 598,
					VoiceSource = 599,
					VRService = 600,
					WedgePart = 601,
					Weld = 602,
					WeldConstraint = 603,
					WireframeHandleAdornment = 604,
					Workspace = 605,
					WorldModel = 606,
					WorldRoot = 607,
					WrapLayer = 608,
					WrapTarget = 609,

				}
			},
			NewDark = {
				MapId = 135148380892747,
				Icons = {
					Accessory = 1,
					Actor = 2,
					AdGui = 3,
					AdPortal = 4,
					AirController = 5,
					AlignOrientation = 6,
					AlignPosition = 7,
					AngularVelocity = 8,
					Animation = 9,
					AnimationConstraint = 10,
					AnimationController = 11,
					AnimationFromVideoCreatorService = 12,
					Animator = 13,
					ArcHandles = 14,
					Atmosphere = 15,
					Attachment = 16,
					AudioAnalyzer = 17,
					AudioChannelMixer = 18,
					AudioChannelSplitter = 19,
					AudioChorus = 20,
					AudioCompressor = 21,
					AudioDeviceInput = 22,
					AudioDeviceOutput = 23,
					AudioDistortion = 24,
					AudioEcho = 25,
					AudioEmitter = 26,
					AudioEqualizer = 27,
					AudioFader = 28,
					AudioFilter = 29,
					AudioFlanger = 30,
					AudioGate = 31,
					AudioLimiter = 32,
					AudioListener = 33,
					AudioPitchShifter = 34,
					AudioPlayer = 35,
					AudioRecorder = 36,
					AudioReverb = 37,
					AudioTextToSpeech = 38,
					AuroraScript = 39,
					AvatarEditorService = 40,
					AvatarSettings = 41,
					Backpack = 42,
					BallSocketConstraint = 43,
					BasePlate = 44,
					Beam = 45,
					BillboardGui = 46,
					BindableEvent = 47,
					BindableFunction = 48,
					BlockMesh = 49,
					BloomEffect = 50,
					BlurEffect = 51,
					BodyAngularVelocity = 52,
					BodyColors = 53,
					BodyForce = 54,
					BodyGyro = 55,
					BodyPosition = 56,
					BodyThrust = 57,
					BodyVelocity = 58,
					Bone = 59,
					BoolValue = 60,
					BoxHandleAdornment = 61,
					Breakpoint = 62,
					BrickColorValue = 63,
					BubbleChatConfiguration = 64,
					Buggaroo = 65,
					Camera = 66,
					CanvasGroup = 67,
					CFrameValue = 68,
					ChannelTabsConfiguration = 69,
					CharacterControllerManager = 70,
					CharacterMesh = 71,
					Chat = 72,
					ChatInputBarConfiguration = 73,
					ChatWindowConfiguration = 74,
					ChorusSoundEffect = 75,
					Class = 76,
					Cleanup = 77,
					ClickDetector = 78,
					ClientReplicator = 79,
					ClimbController = 80,
					Clouds = 81,
					Color = 82,
					ColorCorrectionEffect = 83,
					CompressorSoundEffect = 84,
					ConeHandleAdornment = 85,
					Configuration = 86,
					Constant = 87,
					Constructor = 88,
					Controller = 89,
					CoreGui = 90,
					CornerWedgePart = 91,
					CylinderHandleAdornment = 92,
					CylindricalConstraint = 93,
					Decal = 94,
					DepthOfFieldEffect = 95,
					Dialog = 96,
					DialogChoice = 97,
					DistortionSoundEffect = 98,
					DragDetector = 99,
					EchoSoundEffect = 100,
					EditableImage = 101,
					EditableMesh = 102,
					Enum = 103,
					EnumMember = 104,
					EqualizerSoundEffect = 105,
					Event = 106,
					Explosion = 107,
					FaceControls = 108,
					Field = 109,
					File = 110,
					Fire = 111,
					FlangeSoundEffect = 112,
					Folder = 113,
					ForceField = 114,
					Frame = 115,
					Function = 116,
					GameSettings = 117,
					GroundController = 118,
					Handles = 119,
					HapticEffect = 120,
					HapticService = 121,
					HeightmapImporterService = 122,
					Highlight = 123,
					HingeConstraint = 124,
					Humanoid = 125,
					HumanoidDescription = 126,
					IKControl = 127,
					ImageButton = 128,
					ImageHandleAdornment = 129,
					ImageLabel = 130,
					InputAction = 131,
					InputBinding = 132,
					InputContext = 133,
					Interface = 134,
					IntersectOperation = 135,
					Keyword = 136,
					Lighting = 137,
					LinearVelocity = 138,
					LineForce = 139,
					LineHandleAdornment = 140,
					LocalFile = 141,
					LocalizationService = 142,
					LocalizationTable = 143,
					LocalScript = 144,
					MaterialService = 145,
					MaterialVariant = 146,
					MemoryStoreService = 147,
					MeshPart = 148,
					Meshparts = 149,
					MessagingService = 150,
					Method = 151,
					Model = 152,
					Modelgroups = 153,
					Module = 154,
					ModuleScript = 155,
					Motor6D = 156,
					NegateOperation = 157,
					NetworkClient = 158,
					NoCollisionConstraint = 159,
					Operator = 160,
					PackageLink = 161,
					Pants = 162,
					Part = 163,
					ParticleEmitter = 164,
					Path2D = 165,
					PathfindingLink = 166,
					PathfindingModifier = 167,
					PathfindingService = 168,
					PitchShiftSoundEffect = 169,
					Place = 170,
					Placeholder = 171,
					Plane = 172,
					PlaneConstraint = 173,
					Player = 174,
					Players = 175,
					PluginGuiService = 176,
					PointLight = 177,
					PrismaticConstraint = 178,
					Property = 179,
					ProximityPrompt = 180,
					PublishService = 181,
					Reference = 182,
					RemoteEvent = 183,
					RemoteFunction = 184,
					RenderingTest = 185,
					ReplicatedFirst = 186,
					ReplicatedScriptService = 187,
					ReplicatedStorage = 188,
					ReverbSoundEffect = 189,
					RigidConstraint = 190,
					RobloxPluginGuiService = 191,
					RocketPropulsion = 192,
					RodConstraint = 193,
					RopeConstraint = 194,
					Rotate = 195,
					ScreenGui = 196,
					Script = 197,
					ScrollingFrame = 198,
					Seat = 199,
					Selected_Workspace = 200,
					SelectionBox = 201,
					SelectionSphere = 202,
					ServerScriptService = 203,
					ServerStorage = 204,
					Service = 205,
					Shirt = 206,
					ShirtGraphic = 207,
					SkinnedMeshPart = 208,
					Sky = 209,
					Smoke = 210,
					Snap = 211,
					Snippet = 212,
					SocialService = 213,
					Sound = 214,
					SoundEffect = 215,
					SoundGroup = 216,
					SoundService = 217,
					Sparkles = 218,
					SpawnLocation = 219,
					SpecialMesh = 220,
					SphereHandleAdornment = 221,
					SpotLight = 222,
					SpringConstraint = 223,
					StandalonePluginScripts = 224,
					StarterCharacterScripts = 225,
					StarterGui = 226,
					StarterPack = 227,
					StarterPlayer = 228,
					StarterPlayerScripts = 229,
					Struct = 230,
					StyleDerive = 231,
					StyleLink = 232,
					StyleRule = 233,
					StyleSheet = 234,
					SunRaysEffect = 235,
					SurfaceAppearance = 236,
					SurfaceGui = 237,
					SurfaceLight = 238,
					SurfaceSelection = 239,
					SwimController = 240,
					TaskScheduler = 241,
					Team = 242,
					Teams = 243,
					Terrain = 244,
					TerrainDetail = 245,
					TestService = 246,
					TextBox = 247,
					TextBoxService = 248,
					TextButton = 249,
					TextChannel = 250,
					TextChatCommand = 251,
					TextChatService = 252,
					TextLabel = 253,
					TextString = 254,
					Texture = 255,
					Tool = 256,
					Torque = 257,
					TorsionSpringConstraint = 258,
					Trail = 259,
					TremoloSoundEffect = 260,
					TrussPart = 261,
					TypeParameter = 262,
					UGCValidationService = 263,
					UIAspectRatioConstraint = 264,
					UICorner = 265,
					UIDragDetector = 266,
					UIFlexItem = 267,
					UIGradient = 268,
					UIGridLayout = 269,
					UIListLayout = 270,
					UIPadding = 271,
					UIPageLayout = 272,
					UIScale = 273,
					UISizeConstraint = 274,
					UIStroke = 275,
					UITableLayout = 276,
					UITextSizeConstraint = 277,
					UnionOperation = 278,
					Unit = 279,
					UniversalConstraint = 280,
					UnreliableRemoteEvent = 281,
					UpdateAvailable = 282,
					UserService = 283,
					Value = 284,
					Variable = 285,
					VectorForce = 286,
					VehicleSeat = 287,
					VideoDisplay = 288,
					VideoFrame = 289,
					VideoPlayer = 290,
					ViewportFrame = 291,
					VirtualUser = 292,
					VoiceChannel = 293,
					Voicechat = 294,
					VoiceChatService = 295,
					VRService = 296,
					WedgePart = 297,
					Weld = 298,
					WeldConstraint = 299,
					Wire = 300,
					WireframeHandleAdornment = 301,
					Workspace = 302,
					WorldModel = 303,
					WrapDeformer = 304,
					WrapLayer = 305,
					WrapTarget = 306,
					
					Color3Value = 284,
					IntValue = 284,
					NumberValue = 284,
					ObjectValue = 284,
					RayValue = 284,
					StringValue = 284,
					Vector3Value = 284,
				},
				IconSize = 32,
				Witdh = 18,
				Height = 18,
			},
			NewLight = {
				MapId = "",
				Icons = {
					Class = "rbxasset://studio_svg_textures/Shared/InsertableObjects/Light/Standard/",
				},
				IconSize = 16,
				Witdh = 18,
				Height = 18,
			}
		}
		if Settings.ClassIcon and IconList[Settings.ClassIcon] then
			funcs.ExplorerIcons = {
				["MapId"] = IconList[Settings.ClassIcon].MapId,
				["Icons"] = IconList[Settings.ClassIcon].Icons,
				["IconSize"] = IconList[Settings.ClassIcon].IconSize,
				["Witdh"] = IconList[Settings.ClassIcon].Witdh,
				["Height"] = IconList[Settings.ClassIcon].Height}
		else
			funcs.ExplorerIcons = { ["MapId"] = IconList.Old.MapId, ["Icons"] = IconList.Old.Icons, ["IconSize"] = IconList.Old.IconSize }
		end
		
		

		funcs.GetLabel = function(self)
			local label = Instance.new("ImageLabel")
			self:SetupLabel(label)
			return label
		end

		funcs.SetupLabel = function(self,obj)
			obj.BackgroundTransparency = 1
			obj.ImageRectOffset = Vector2.new(0, 0)
			obj.ImageRectSize = Vector2.new(self.IconSizeX, self.IconSizeY)
			obj.ScaleType = Enum.ScaleType.Crop
			obj.Size = UDim2.new(0, self.IconSizeX, 0, self.IconSizeY)
		end

		funcs.Display = function(self,obj,index)
			obj.Image = self.MapId
			obj.ImageRectSize = Vector2.new(self.IconSizeX, self.IconSizeY)
			if not self.NumX then
				obj.ImageRectOffset = Vector2.new(self.IconSizeX*index, 0)
			else
				obj.ImageRectOffset = Vector2.new(self.IconSizeX*(index % self.NumX), self.IconSizeY*math.floor(index / self.NumX))
			end
		end

		funcs.DisplayByKey = function(self, obj, key)
			if self.IndexDict[key] then
				self:Display(obj, self.IndexDict[key])
			else
				local rmdEntry = RMD.Classes[obj.ClassName]
				Explorer.ClassIcons:Display(obj, rmdEntry and rmdEntry.ExplorerImageIndex or 0)
			end
		end

		funcs.IconDehash = function(self, _id)
			return math.floor(_id / 14 % 14), math.floor(_id % 14)
		end
		
		local ClassNameNoImage = {}
		funcs.GetExplorerIcon = function(self, obj, index)
			if Settings.ClassIcon == "Vanilla3" then
				obj.Size = UDim2.fromOffset(16, 16)

				index = (self.ExplorerIcons.Icons[index] or 250) - 1
				obj.ImageRectOffset = Vector2.new(funcs.ExplorerIcons.IconSize * (index % funcs.ExplorerIcons.Height), funcs.ExplorerIcons.IconSize * math.floor(index / funcs.ExplorerIcons.Height))
				obj.ImageRectSize = Vector2.new(funcs.ExplorerIcons.IconSize, funcs.ExplorerIcons.IconSize)
			elseif Settings.ClassIcon == "Old" then
				index = (self.ExplorerIcons.Icons[index] or 0)
				local row, col = self:IconDehash(index)
				local MapSize = Vector2.new(256, 256)
				local pad, border = 2, 1

				obj.Position = UDim2.new(-col - (pad * (col + 1) + border) / funcs.ExplorerIcons.IconSize, 0, -row - (pad * (row + 1) + border) / funcs.ExplorerIcons.IconSize, 0)
				obj.Size = UDim2.new(MapSize.X / funcs.ExplorerIcons.IconSize, 0, MapSize.Y / funcs.ExplorerIcons.IconSize, 0)
			elseif Settings.ClassIcon == "NewLight" or Settings.ClassIcon == "NewDark" then
				local isService = string.find(index, "Service") and game:GetService(index)
				
				obj.Size = UDim2.fromOffset(16, 16)
				index = (self.ExplorerIcons.Icons[index] or (isService and self.ExplorerIcons.Icons.Service) or self.ExplorerIcons.Icons.Placeholder) - 1
				obj.ImageRectOffset = Vector2.new(funcs.ExplorerIcons.IconSize * (index % funcs.ExplorerIcons.Height), funcs.ExplorerIcons.IconSize * math.floor(index / funcs.ExplorerIcons.Height))
				obj.ImageRectSize = Vector2.new(funcs.ExplorerIcons.IconSize, funcs.ExplorerIcons.IconSize)
			else
				index = (self.ExplorerIcons.Icons[index] or 0)
				local row, col = self:IconDehash(index)
				local MapSize = Vector2.new(256, 256)
				local pad, border = 2, 1

				obj.Position = UDim2.new(-col - (pad * (col + 1) + border) / funcs.ExplorerIcons.IconSize, 0, -row - (pad * (row + 1) + border) / funcs.ExplorerIcons.IconSize, 0)
				obj.Size = UDim2.new(MapSize.X / funcs.ExplorerIcons.IconSize, 0, MapSize.Y / funcs.ExplorerIcons.IconSize, 0)
			end
			
		end

		funcs.DisplayExplorerIcons = function(self, Frame, index)
			if Frame:FindFirstChild("IconMap") then
				self:GetExplorerIcon(Frame.IconMap, index)
			else
				Frame.ClipsDescendants = true

				local obj = Instance.new("ImageLabel", Frame)
				obj.BackgroundTransparency = 1
				obj.Image = ("http://www.roblox.com/asset/?id=" .. (self.ExplorerIcons.MapId))
				obj.Name = "IconMap"
				self:GetExplorerIcon(obj, index)
			end
		end

		funcs.SetDict = function(self,dict)
			self.IndexDict = dict
		end

		local mt = {}
		mt.__index = funcs

		local function new(mapId,mapSizeX,mapSizeY,iconSizeX,iconSizeY)
			local obj = setmetatable({
				MapId = mapId,
				MapSizeX = mapSizeX,
				MapSizeY = mapSizeY,
				IconSizeX = iconSizeX,
				IconSizeY = iconSizeY,
				NumX = mapSizeX/iconSizeX,
				IndexDict = {}
			}, mt)
			return obj
		end

		local function newLinear(mapId,iconSizeX,iconSizeY)
			local obj = setmetatable({
				MapId = mapId,
				IconSizeX = iconSizeX,
				IconSizeY = iconSizeY,
				IndexDict = {}
			},mt)
			return obj
		end
		
		local function getIconDataFromName(name)
			return IconList[name] or error("Name not found")
		end

		return {new = new, newLinear = newLinear, getIconDataFromName = getIconDataFromName}
	end)()

	Lib.ScrollBar = (function()
		local funcs = {}
		local user = service.UserInputService
		local mouse = plr:GetMouse()
		local checkMouseInGui = Lib.CheckMouseInGui
		local createArrow = Lib.CreateArrow

		local function drawThumb(self)
			local total = self.TotalSpace
			local visible = self.VisibleSpace
			local index = self.Index
			local scrollThumb = self.GuiElems.ScrollThumb
			local scrollThumbFrame = self.GuiElems.ScrollThumbFrame

			if not (self:CanScrollUp()	or self:CanScrollDown()) then
				scrollThumb.Visible = false
			else
				scrollThumb.Visible = true
			end

			if self.Horizontal then
				scrollThumb.Size = UDim2.new(visible/total,0,1,0)
				if scrollThumb.AbsoluteSize.X < 16 then
					scrollThumb.Size = UDim2.new(0,16,1,0)
				end
				local fs = scrollThumbFrame.AbsoluteSize.X
				local bs = scrollThumb.AbsoluteSize.X
				scrollThumb.Position = UDim2.new(self:GetScrollPercent()*(fs-bs)/fs,0,0,0)
			else
				scrollThumb.Size = UDim2.new(1,0,visible/total,0)
				if scrollThumb.AbsoluteSize.Y < 16 then
					scrollThumb.Size = UDim2.new(1,0,0,16)
				end
				local fs = scrollThumbFrame.AbsoluteSize.Y
				local bs = scrollThumb.AbsoluteSize.Y
				scrollThumb.Position = UDim2.new(0,0,self:GetScrollPercent()*(fs-bs)/fs,0)
			end
		end

		local function createFrame(self)
			local newFrame = createSimple("Frame",{Style=0,Active=true,AnchorPoint=Vector2.new(0,0),BackgroundColor3=Color3.new(0.35294118523598,0.35294118523598,0.35294118523598),BackgroundTransparency=0,BorderColor3=Color3.new(0.10588236153126,0.16470588743687,0.20784315466881),BorderSizePixel=0,ClipsDescendants=false,Draggable=false,Position=UDim2.new(1,-16,0,0),Rotation=0,Selectable=false,Size=UDim2.new(0,16,1,0),SizeConstraint=0,Visible=true,ZIndex=1,Name="ScrollBar",})
			local button1, button2

			if self.Horizontal then
				newFrame.Size = UDim2.new(1,0,0,16)
				button1 = createSimple("ImageButton",{
					Parent = newFrame,
					Name = "Left",
					Size = UDim2.new(0,16,0,16),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					AutoButtonColor = false
				})
				createArrow(16,4,"left").Parent = button1
				button2 = createSimple("ImageButton",{
					Parent = newFrame,
					Name = "Right",
					Position = UDim2.new(1,-16,0,0),
					Size = UDim2.new(0,16,0,16),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					AutoButtonColor = false
				})
				createArrow(16,4,"right").Parent = button2
			else
				newFrame.Size = UDim2.new(0,16,1,0)
				button1 = createSimple("ImageButton",{
					Parent = newFrame,
					Name = "Up",
					Size = UDim2.new(0,16,0,16),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					AutoButtonColor = false
				})
				createArrow(16,4,"up").Parent = button1
				button2 = createSimple("ImageButton",{
					Parent = newFrame,
					Name = "Down",
					Position = UDim2.new(0,0,1,-16),
					Size = UDim2.new(0,16,0,16),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					AutoButtonColor = false
				})
				createArrow(16,4,"down").Parent = button2
			end

			local scrollThumbFrame = createSimple("ImageButton", {
				BackgroundTransparency = 1,
				Parent = newFrame
			})
			if self.Horizontal then
				scrollThumbFrame.Position = UDim2.new(0,16,0,0)
				scrollThumbFrame.Size = UDim2.new(1,-32,1,0)
			else
				scrollThumbFrame.Position = UDim2.new(0,0,0,16)
				scrollThumbFrame.Size = UDim2.new(1,0,1,-32)
			end

			local scrollThumb = createSimple("Frame", {
				BackgroundColor3 = Color3.new(120/255, 120/255, 120/255),
				BorderSizePixel = 0,
				Parent = scrollThumbFrame
			})

			local markerFrame = createSimple("Frame", {
				BackgroundTransparency = 1,
				Name = "Markers",
				Size = UDim2.new(1, 0, 1, 0),
				Parent = scrollThumbFrame
			})

			local buttonPress = false
			local thumbPress = false
			local thumbFramePress = false

			local function handleButtonPress(button, scrollDirection)
				if self:CanScroll(scrollDirection) then
					button.BackgroundTransparency = 0.5
					self:ScrollToDirection(scrollDirection)
					self.Scrolled:Fire()
					local buttonTick = tick()
					local releaseEvent
					releaseEvent = user.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							releaseEvent:Disconnect()
							button.BackgroundTransparency = checkMouseInGui(button) and 0.8 or 1
							buttonPress = false
						end
					end)
					while buttonPress do
						if tick() - buttonTick >= 0.25 and self:CanScroll(scrollDirection) then
							self:ScrollToDirection(scrollDirection)
							self.Scrolled:Fire()
						end
						task.wait()
					end
				end
			end

			button1.MouseButton1Down:Connect(function(input)
				buttonPress = true
				handleButtonPress(button1, "Up")
			end)

			button1.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					button1.BackgroundTransparency = 1
				end
			end)

			button2.MouseButton1Down:Connect(function(input)
				buttonPress = true
				handleButtonPress(button2, "Down")
			end)

			button2.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					button2.BackgroundTransparency = 1
				end
			end)

			scrollThumb.InputBegan:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
					local dir = self.Horizontal and "X" or "Y"
					local lastThumbPos = nil
					thumbPress = true
					scrollThumb.BackgroundTransparency = 0
					local mouseOffset = mouse[dir] - scrollThumb.AbsolutePosition[dir]
					local releaseEvent
					local mouseEvent

					releaseEvent = user.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							releaseEvent:Disconnect()
							if mouseEvent then mouseEvent:Disconnect() end
							scrollThumb.BackgroundTransparency = 0.2
							thumbPress = false
						end
					end)

					mouseEvent = user.InputChanged:Connect(function(input)
						if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) and thumbPress then
							local thumbFrameSize = scrollThumbFrame.AbsoluteSize[dir] - scrollThumb.AbsoluteSize[dir]
							local pos = mouse[dir] - scrollThumbFrame.AbsolutePosition[dir] - mouseOffset
							if pos > thumbFrameSize then pos = thumbFrameSize
							elseif pos < 0 then pos = 0 end
							if lastThumbPos ~= pos then
								lastThumbPos = pos
								self:ScrollTo(math.floor(0.5 + pos / thumbFrameSize * (self.TotalSpace - self.VisibleSpace)))
							end
						end
					end)
				end
			end)

			scrollThumb.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
					scrollThumb.BackgroundTransparency = 0
				end
			end)

			scrollThumbFrame.InputBegan:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and not checkMouseInGui(scrollThumb) then
					local dir = self.Horizontal and "X" or "Y"
					local scrollDir = (mouse[dir] >= scrollThumb.AbsolutePosition[dir] + scrollThumb.AbsoluteSize[dir]) and 1 or 0
					local function doTick()
						local scrollSize = self.VisibleSpace - 1
						if scrollDir == 0 and mouse[dir] < scrollThumb.AbsolutePosition[dir] then
							self:ScrollTo(self.Index - scrollSize)
						elseif scrollDir == 1 and mouse[dir] >= scrollThumb.AbsolutePosition[dir] + scrollThumb.AbsoluteSize[dir] then
							self:ScrollTo(self.Index + scrollSize)
						end
					end

					thumbPress = false
					thumbFramePress = true
					doTick()
					local thumbFrameTick = tick()
					local releaseEvent
					releaseEvent = user.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							releaseEvent:Disconnect()
							thumbFramePress = false
						end
					end)

					while thumbFramePress do
						if tick() - thumbFrameTick >= 0.3 and checkMouseInGui(scrollThumbFrame) then
							doTick()
						end
						task.wait()
					end
				end
			end)

			newFrame.MouseWheelForward:Connect(function()
				self:ScrollTo(self.Index - self.WheelIncrement)
			end)

			newFrame.MouseWheelBackward:Connect(function()
				self:ScrollTo(self.Index + self.WheelIncrement)
			end)

			self.GuiElems.ScrollThumb = scrollThumb
			self.GuiElems.ScrollThumbFrame = scrollThumbFrame
			self.GuiElems.Button1 = button1
			self.GuiElems.Button2 = button2
			self.GuiElems.MarkerFrame = markerFrame

			return newFrame
		end

		funcs.Update = function(self,nocallback)
			local total = self.TotalSpace
			local visible = self.VisibleSpace
			local index = self.Index
			local button1 = self.GuiElems.Button1
			local button2 = self.GuiElems.Button2

			self.Index = math.clamp(self.Index, 0, math.max(0, total - visible))

			if self.LastTotalSpace ~= self.TotalSpace then
				self.LastTotalSpace = self.TotalSpace
				self:UpdateMarkers()
			end

			if self:CanScrollUp() then
				for i,v in pairs(button1.Arrow:GetChildren()) do
					v.BackgroundTransparency = 0
				end
			else
				button1.BackgroundTransparency = 1
				for i,v in pairs(button1.Arrow:GetChildren()) do
					v.BackgroundTransparency = 0.5
				end
			end
			if self:CanScrollDown() then
				for i,v in pairs(button2.Arrow:GetChildren()) do
					v.BackgroundTransparency = 0
				end
			else
				button2.BackgroundTransparency = 1
				for i,v in pairs(button2.Arrow:GetChildren()) do
					v.BackgroundTransparency = 0.5
				end
			end

			drawThumb(self)
		end

		funcs.UpdateMarkers = function(self)
			local markerFrame = self.GuiElems.MarkerFrame
			markerFrame:ClearAllChildren()

			for i,v in pairs(self.Markers) do
				if i < self.TotalSpace then
					createSimple("Frame", {
						BackgroundTransparency = 0,
						BackgroundColor3 = v,
						BorderSizePixel = 0,
						Position = self.Horizontal and UDim2.new(i/self.TotalSpace,0,1,-6) or UDim2.new(1,-6,i/self.TotalSpace,0),
						Size = self.Horizontal and UDim2.new(0,1,0,6) or UDim2.new(0,6,0,1),
						Name = "Marker"..tostring(i),
						Parent = markerFrame
					})
				end
			end
		end

		funcs.AddMarker = function(self,ind,color)
			self.Markers[ind] = color or Color3.new(0,0,0)
		end
		funcs.ScrollTo = function(self, ind, nocallback)
			self.Index = ind
			self:Update()
			if not nocallback then
				self.Scrolled:Fire()
			end
		end
		funcs.ScrollUp = function(self)
			self.Index = self.Index - self.Increment
			self:Update()
		end
		funcs.CanScroll = function(self, direction)
			if direction == "Up" then
				return self:CanScrollUp()
			elseif direction == "Down" then
				return self:CanScrollDown()
			end
			return false
		end
		funcs.ScrollDown = function(self)
			self.Index = self.Index + self.Increment
			self:Update()
		end
		funcs.CanScrollUp = function(self)
			return self.Index > 0
		end
		funcs.CanScrollDown = function(self)
			return self.Index + self.VisibleSpace < self.TotalSpace
		end
		funcs.GetScrollPercent = function(self)
			return self.Index/(self.TotalSpace-self.VisibleSpace)
		end
		funcs.SetScrollPercent = function(self,perc)
			self.Index = math.floor(perc*(self.TotalSpace-self.VisibleSpace))
			self:Update()
		end
		funcs.ScrollToDirection = function(self, Direaction)
			if Direaction == "Up" then
				self:ScrollUp()
			elseif Direaction == "Down" then
				self:ScrollDown()
			end
		end

		funcs.Texture = function(self,data)
			self.ThumbColor = data.ThumbColor or Color3.new(0,0,0)
			self.ThumbSelectColor = data.ThumbSelectColor or Color3.new(0,0,0)
			self.GuiElems.ScrollThumb.BackgroundColor3 = data.ThumbColor or Color3.new(0,0,0)
			self.Gui.BackgroundColor3 = data.FrameColor or Color3.new(0,0,0)
			self.GuiElems.Button1.BackgroundColor3 = data.ButtonColor or Color3.new(0,0,0)
			self.GuiElems.Button2.BackgroundColor3 = data.ButtonColor or Color3.new(0,0,0)
			for i,v in pairs(self.GuiElems.Button1.Arrow:GetChildren()) do
				v.BackgroundColor3 = data.ArrowColor or Color3.new(0,0,0)
			end
			for i,v in pairs(self.GuiElems.Button2.Arrow:GetChildren()) do
				v.BackgroundColor3 = data.ArrowColor or Color3.new(0,0,0)
			end
		end

		funcs.SetScrollFrame = function(self,frame)
			if self.ScrollUpEvent then self.ScrollUpEvent:Disconnect() self.ScrollUpEvent = nil end
			if self.ScrollDownEvent then self.ScrollDownEvent:Disconnect() self.ScrollDownEvent = nil end
			self.ScrollUpEvent = frame.MouseWheelForward:Connect(function() self:ScrollTo(self.Index - self.WheelIncrement) end)
			self.ScrollDownEvent = frame.MouseWheelBackward:Connect(function() self:ScrollTo(self.Index + self.WheelIncrement) end)
		end

		local mt = {}
		mt.__index = funcs

		local function new(hor)
			local obj = setmetatable({
				Index = 0,
				VisibleSpace = 0,
				TotalSpace = 0,
				Increment = 1,
				WheelIncrement = 1,
				Markers = {},
				GuiElems = {},
				Horizontal = hor,
				LastTotalSpace = 0,
				Scrolled = Lib.Signal.new()
			},mt)
			obj.Gui = createFrame(obj)
			obj:Texture({
				ThumbColor = Color3.fromRGB(60,60,60),
				ThumbSelectColor = Color3.fromRGB(75,75,75),
				ArrowColor = Color3.new(1,1,1),
				FrameColor = Color3.fromRGB(40,40,40),
				ButtonColor = Color3.fromRGB(75,75,75)
			})
			return obj
		end

		return {new = new}
	end)()

	Lib.Window = (function()
		local funcs = {}
		local static = {MinWidth = 200, FreeWidth = 200}
		local mouse = plr:GetMouse()
		local sidesGui,alignIndicator
		local visibleWindows = {}
		local leftSide = {Width = 300, Windows = {}, ResizeCons = {}, Hidden = true}
		local rightSide = {Width = 300, Windows = {}, ResizeCons = {}, Hidden = true}

		local displayOrderStart
		local sideDisplayOrder
		local sideTweenInfo = TweenInfo.new(0.3,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
		local tweens = {}
		local isA = game.IsA

		local theme = {
			MainColor1 = Color3.fromRGB(52,52,52),
			MainColor2 = Color3.fromRGB(45,45,45),
			Button = Color3.fromRGB(60,60,60)
		}

		local function stopTweens()
			for i = 1,#tweens do
				tweens[i]:Cancel()
			end
			tweens = {}
		end

		local function resizeHook(self,resizer,dir)
			local pressing = false
			
			local guiMain = self.GuiElems.Main
			
			resizer.MouseEnter:Connect(function() resizer.BackgroundTransparency = 0.5 end)
			resizer.MouseButton1Down:Connect(function() pressing = true resizer.BackgroundTransparency = 0.5 end)
			resizer.MouseButton1Up:Connect(function() pressing = false resizer.BackgroundTransparency = 1 end)
			
			
			
			resizer.InputBegan:Connect(function(input)
				if not self.Dragging and not self.Resizing and self.Resizable and self.ResizableInternal and pressing then
					local isH = dir:find("[WE]") and true
					local isV = dir:find("[NS]") and true
					local signX = dir:find("W",1,true) and -1 or 1
					local signY = dir:find("N",1,true) and -1 or 1

					if self.Minimized and isV then return end
					
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						
						local releaseEvent, mouseEvent

						local offX = input.Position.X - resizer.AbsolutePosition.X
						local offY = input.Position.Y - resizer.AbsolutePosition.Y

						self.Resizing = resizer
						
						releaseEvent = service.UserInputService.InputEnded:Connect(function(input)
							if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
								releaseEvent:Disconnect()
								if mouseEvent then mouseEvent:Disconnect() end
								self.Resizing = false
								resizer.BackgroundTransparency = 1
							end
						end)

						mouseEvent = service.UserInputService.InputChanged:Connect(function(input)
							if self.Resizable and self.ResizableInternal and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
								self:StopTweens()
								local deltaX = input.Position.X - resizer.AbsolutePosition.X - offX
								local deltaY = input.Position.Y - resizer.AbsolutePosition.Y - offY

								if guiMain.AbsoluteSize.X + deltaX * signX < self.MinX then deltaX = signX * (self.MinX - guiMain.AbsoluteSize.X) end
								if guiMain.AbsoluteSize.Y + deltaY * signY < self.MinY then deltaY = signY * (self.MinY - guiMain.AbsoluteSize.Y) end
								if signY < 0 and guiMain.AbsolutePosition.Y + deltaY < 0 then deltaY = -guiMain.AbsolutePosition.Y end

								guiMain.Position = guiMain.Position + UDim2.new(0, (signX < 0 and deltaX or 0), 0, (signY < 0 and deltaY or 0))
								self.SizeX = self.SizeX + (isH and deltaX * signX or 0)
								self.SizeY = self.SizeY + (isV and deltaY * signY or 0)
								guiMain.Size = UDim2.new(0, self.SizeX, 0, self.Minimized and 20 or self.SizeY)
							end
						end)
					end
				end
			end)

			resizer.InputEnded:Connect(function(input)
				--if input.UserInputType == Enum.UserInputType.Touch and Main.AllowDraggableOnMobile == false then return end
				if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) and self.Resizing ~= resizer then
					resizer.BackgroundTransparency = 1
				end
			end)
		end

		local updateWindows

		local function moveToTop(window)
			local found = table.find(visibleWindows,window)
			if found then
				table.remove(visibleWindows,found)
				table.insert(visibleWindows,1,window)
				updateWindows()
			end
		end

		local function sideHasRoom(side,neededSize)
			local maxY = sidesGui.AbsoluteSize.Y - (math.max(0,#side.Windows - 1) * 4)
			local inc = 0
			for i,v in pairs(side.Windows) do
				inc = inc + (v.MinY or 100)
				if inc > maxY - neededSize then return false end
			end

			return true
		end

		local function getSideInsertPos(side,curY)
			local pos = #side.Windows + 1
			local range = {0,sidesGui.AbsoluteSize.Y}

			for i,v in pairs(side.Windows) do
				local midPos = v.PosY + v.SizeY/2
				if curY <= midPos then
					pos = i
					range[2] = midPos
					break
				else
					range[1] = midPos
				end
			end

			return pos,range
		end

		local function focusInput(self,obj)
			if isA(obj,"GuiButton") then
				obj.MouseButton1Down:Connect(function()
					moveToTop(self)
				end)
			elseif isA(obj,"TextBox") then
				obj.Focused:Connect(function()
					moveToTop(self)
				end)
			end
		end

		local createGui = function(self)
			local gui = create({
				{1,"ScreenGui",{Name="Window",}},
				{2,"Frame",{Active=true,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="Main",Parent={1},Position=UDim2.new(0.40000000596046,0,0.40000000596046,0),Size=UDim2.new(0,300,0,300),}},
				--[[background mod set to 0.05]]	{3,"Frame",{BackgroundColor3=Color3.new(0.17647059261799,0.17647059261799,0.17647059261799),BorderSizePixel=0,Name="Content",Parent={2},Position=UDim2.new(0,0,0,20),Size=UDim2.new(1,0,1,-20),ClipsDescendants=true}},
				{4,"Frame",{BackgroundColor3=Color3.fromRGB(33,33,33),BorderSizePixel=0,Name="Line",Parent={3},Size=UDim2.new(1,0,0,1),}},
				{5,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.20392157137394,0.20392157137394,0.20392157137394),BorderSizePixel=0,Name="TopBar",Parent={2},Size=UDim2.new(1,0,0,20),Text = ""}},
				{6,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={5},Position=UDim2.new(0,5,0,0),Size=UDim2.new(1,-10,0,20),Text="Window",TextColor3=Color3.new(1,1,1),TextSize=14,TextXAlignment=0}},
				{7,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Close",Parent={5},Position=UDim2.new(1,-18,0,2),Size=UDim2.new(0,16,0,16),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,}},
				{8,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://5054663650",Parent={7},Position=UDim2.new(0,3,0,3),Size=UDim2.new(0,10,0,10),}},
				{9,"UICorner",{CornerRadius=UDim.new(0,4),Parent={7},}},
				--[[lol mod]]	{9,"UICorner",{CornerRadius=UDim.new(0,4),Parent={2},}},
				{10,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Minimize",Parent={5},Position=UDim2.new(1,-36,0,2),Size=UDim2.new(0,16,0,16),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,}},
				{11,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://5034768003",Parent={10},Position=UDim2.new(0,3,0,3),Size=UDim2.new(0,10,0,10),}},
				{12,"UICorner",{CornerRadius=UDim.new(0,4),Parent={10},}},
				{13,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Image="rbxassetid://1427967925",Name="Outlines",Parent={2},Position=UDim2.new(0,-5,0,-5),ScaleType=1,Size=UDim2.new(1,10,1,10),SliceCenter=Rect.new(6,6,25,25),TileSize=UDim2.new(0,20,0,20),}},
				{14,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="ResizeControls",Parent={2},Position=UDim2.new(0,-5,0,-5),Size=UDim2.new(1,10,1,10),}},
				{15,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.27450981736183,0.27450981736183,0.27450981736183),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="North",Parent={14},Position=UDim2.new(0,5,0,0),Size=UDim2.new(1,-10,0,5),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{16,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.27450981736183,0.27450981736183,0.27450981736183),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="South",Parent={14},Position=UDim2.new(0,5,1,-5),Size=UDim2.new(1,-10,0,5),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{17,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.27450981736183,0.27450981736183,0.27450981736183),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="NorthEast",Parent={14},Position=UDim2.new(1,-5,0,0),Size=UDim2.new(0,5,0,5),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{18,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.27450981736183,0.27450981736183,0.27450981736183),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="East",Parent={14},Position=UDim2.new(1,-5,0,5),Size=UDim2.new(0,5,1,-10),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{19,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.27450981736183,0.27450981736183,0.27450981736183),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="West",Parent={14},Position=UDim2.new(0,0,0,5),Size=UDim2.new(0,5,1,-10),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{20,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.27450981736183,0.27450981736183,0.27450981736183),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="SouthEast",Parent={14},Position=UDim2.new(1,-5,1,-5),Size=UDim2.new(0,5,0,5),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{21,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.27450981736183,0.27450981736183,0.27450981736183),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="NorthWest",Parent={14},Size=UDim2.new(0,5,0,5),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{22,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.27450981736183,0.27450981736183,0.27450981736183),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="SouthWest",Parent={14},Position=UDim2.new(0,0,1,-5),Size=UDim2.new(0,5,0,5),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
			})

			local guiMain = gui.Main
			local guiTopBar = guiMain.TopBar
			local guiResizeControls = guiMain.ResizeControls

			self.GuiElems.Main = guiMain
			self.GuiElems.TopBar = guiMain.TopBar
			self.GuiElems.Content = guiMain.Content
			self.GuiElems.Line = guiMain.Content.Line
			self.GuiElems.Outlines = guiMain.Outlines
			self.GuiElems.Title = guiTopBar.Title
			self.GuiElems.Close = guiTopBar.Close
			self.GuiElems.Minimize = guiTopBar.Minimize
			self.GuiElems.ResizeControls = guiResizeControls
			self.ContentPane = guiMain.Content
			if service.UserInputService.TouchEnabled then
				guiTopBar.BackgroundColor3=Color3.fromRGB(35,44,57)
				guiMain.Content.BackgroundColor3=Color3.fromRGB(25,31,41)
				guiTopBar.Title.TextColor3=Color3.fromRGB(231,240,252)
				guiMain.Content.Line.BackgroundColor3=Color3.fromRGB(62,80,101)
			end
			
			-- dont mind this, im testing what if the frame background is blurry 
			--blur.new(guiMain.Content, "Rectangle")

			--blur.updateAll()
			
			local ButtonDown = false
			guiTopBar.MouseButton1Down:Connect(function() ButtonDown = true end)
			guiTopBar.MouseButton1Up:Connect(function() ButtonDown = false end)

			if Settings.Window.TitleOnMiddle then
				self.GuiElems.Title.TextXAlignment = 2
				self.GuiElems.Title.Size = UDim2.new(1,-20,0,20)
			end

			if Settings.Window.Transparency then
				self.GuiElems.Content.BackgroundTransparency = Settings.Window.Transparency
				--self.GuiElems
			end


			guiTopBar.InputBegan:Connect(function(input)
				if input.UserInputState == Enum.UserInputState.Begin and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and Lib.TouchGesture.inside(guiTopBar,input.Position) and not Lib.TouchGesture.inside(guiTopBar.Close,input.Position) and not Lib.TouchGesture.inside(guiTopBar.Minimize,input.Position) and not guiDragging then
					local owner=input
					local isTouch=owner.UserInputType==Enum.UserInputType.Touch
					if self.Draggable then
						local releaseEvent, mouseEvent, focusEvent

						local maxX = sidesGui.AbsoluteSize.X
						local initX = guiMain.AbsolutePosition.X
						local initY = guiMain.AbsolutePosition.Y
						local offX = input.Position.X - initX
						local offY = input.Position.Y - initY

						local alignInsertPos, alignInsertSide

						guiDragging = true

						releaseEvent = service.UserInputService.InputEnded:Connect(function(input)
							if (isTouch and input==owner) or (not isTouch and input.UserInputType==Enum.UserInputType.MouseButton1) then
								releaseEvent:Disconnect()
								if focusEvent then focusEvent:Disconnect() end
								if mouseEvent then mouseEvent:Disconnect() end
								guiDragging = false
								alignIndicator.Parent = nil
								if alignInsertSide and input.UserInputState ~= Enum.UserInputState.Cancel then
									local targetSide = (alignInsertSide == "left" and leftSide) or (alignInsertSide == "right" and rightSide)
									self:AlignTo(targetSide, alignInsertPos)
								end
							end
						end)

						focusEvent = service.UserInputService.WindowFocusReleased:Connect(function()
							if releaseEvent then releaseEvent:Disconnect() end
							if mouseEvent then mouseEvent:Disconnect() end
							if focusEvent then focusEvent:Disconnect() end
							guiDragging=false
							alignIndicator.Parent=nil
						end)
						mouseEvent = service.UserInputService.InputChanged:Connect(function(input)
							if ((isTouch and input==owner) or (not isTouch and input.UserInputType == Enum.UserInputType.MouseMovement)) and self.Draggable and not self.Closed and (isTouch or ButtonDown) then
								if self.Aligned then
									if leftSide.Resizing or rightSide.Resizing then return end
									local posX, posY = input.Position.X - offX, input.Position.Y - offY
									local delta = math.sqrt((posX - initX)^2 + (posY - initY)^2)
									if delta >= 5 then
										self:SetAligned(false)
									end
								else
									local inputX, inputY = input.Position.X, input.Position.Y
									local posX, posY = inputX - offX, inputY - offY
									if posY < 0 then posY = 0 end
									if isTouch then
										posX=math.clamp(posX,0,math.max(0,maxX-guiMain.AbsoluteSize.X))
										posY=math.clamp(posY,0,math.max(0,sidesGui.AbsoluteSize.Y-20))
									end
									guiMain.Position = UDim2.new(0, posX, 0, posY)

									if self.Resizable and self.Alignable then
										if inputX < 25 then
											if sideHasRoom(leftSide, self.MinY or 100) then
												local insertPos, range = getSideInsertPos(leftSide, inputY)
												alignIndicator.Indicator.Position = UDim2.new(0, -15, 0, range[1])
												alignIndicator.Indicator.Size = UDim2.new(0, 40, 0, range[2] - range[1])
												Lib.ShowGui(alignIndicator)
												alignInsertPos = insertPos
												alignInsertSide = "left"
												return
											end
										elseif inputX >= maxX - 25 then
											if sideHasRoom(rightSide, self.MinY or 100) then
												local insertPos, range = getSideInsertPos(rightSide, inputY)
												alignIndicator.Indicator.Position = UDim2.new(0, maxX - 25, 0, range[1])
												alignIndicator.Indicator.Size = UDim2.new(0, 40, 0, range[2] - range[1])
												Lib.ShowGui(alignIndicator)
												alignInsertPos = insertPos
												alignInsertSide = "right"
												return
											end
										end
									end
									alignIndicator.Parent = nil
									alignInsertPos = nil
									alignInsertSide = nil
								end
							end
						end)
					end
				end
			end)

			guiTopBar.Close.MouseButton1Click:Connect(function()
				if self.Closed then return end
				self:Close()
			end)

			guiTopBar.Minimize.MouseButton1Click:Connect(function()
				if self.Closed then return end
				if self.Aligned then
					self:SetAligned(false)
				else
					self:SetMinimized()
				end
			end)

			guiTopBar.Minimize.MouseButton2Click:Connect(function()
				if self.Closed then return end
				if not self.Aligned then
					self:SetMinimized(nil,2)
					guiTopBar.Minimize.BackgroundTransparency = 1
				end
			end)

			guiMain.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch and not self.Aligned and not self.Closed then
					moveToTop(self)
				end
			end)

			guiMain:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
				local absPos = guiMain.AbsolutePosition
				self.PosX = absPos.X
				self.PosY = absPos.Y
			end)

			resizeHook(self,guiResizeControls.North,"N")
			resizeHook(self,guiResizeControls.NorthEast,"NE")
			resizeHook(self,guiResizeControls.East,"E")
			resizeHook(self,guiResizeControls.SouthEast,"SE")
			resizeHook(self,guiResizeControls.South,"S")
			resizeHook(self,guiResizeControls.SouthWest,"SW")
			resizeHook(self,guiResizeControls.West,"W")
			resizeHook(self,guiResizeControls.NorthWest,"NW")

			guiMain.Size = UDim2.new(0,self.SizeX,0,self.SizeY)

			gui.DescendantAdded:Connect(function(obj) focusInput(self,obj) end)
			local descs = gui:GetDescendants()
			for i = 1,#descs do
				focusInput(self,descs[i])
			end

			self.MinimizeAnim = Lib.ButtonAnim(guiTopBar.Minimize)
			self.CloseAnim = Lib.ButtonAnim(guiTopBar.Close)

			return gui
		end

		local function updateSideFrames(noTween)
			stopTweens()
			leftSide.Frame.Size = UDim2.new(0,leftSide.Width,1,0)
			rightSide.Frame.Size = UDim2.new(0,rightSide.Width,1,0)
			leftSide.Frame.Resizer.Position = UDim2.new(0,leftSide.Width,0,0)
			rightSide.Frame.Resizer.Position = UDim2.new(0,-5,0,0)

			--leftSide.Frame.Visible = (#leftSide.Windows > 0)
			--rightSide.Frame.Visible = (#rightSide.Windows > 0)

			--[[if #leftSide.Windows > 0 and leftSide.Frame.Position == UDim2.new(0,-leftSide.Width-5,0,0) then
				leftSide.Frame:TweenPosition(UDim2.new(0,0,0,0),Enum.EasingDirection.Out,Enum.EasingStyle.Quad,0.3,true)
			elseif #leftSide.Windows == 0 and leftSide.Frame.Position == UDim2.new(0,0,0,0) then
				leftSide.Frame:TweenPosition(UDim2.new(0,-leftSide.Width-5,0,0),Enum.EasingDirection.Out,Enum.EasingStyle.Quad,0.3,true)
			end
			local rightTweenPos = (#rightSide.Windows == 0 and UDim2.new(1,5,0,0) or UDim2.new(1,-rightSide.Width,0,0))
			rightSide.Frame:TweenPosition(rightTweenPos,Enum.EasingDirection.Out,Enum.EasingStyle.Quad,0.3,true)]]
			local leftHidden = #leftSide.Windows == 0 or leftSide.Hidden
			local rightHidden = #rightSide.Windows == 0 or rightSide.Hidden
			local leftPos = (leftHidden and UDim2.new(0,-leftSide.Width-10,0,0) or UDim2.new(0,0,0,0))
			local rightPos = (rightHidden and UDim2.new(1,10,0,0) or UDim2.new(1,-rightSide.Width,0,0))

			sidesGui.LeftToggle.Text = leftHidden and ">" or "<"
			sidesGui.RightToggle.Text = rightHidden and "<" or ">"

			if not noTween then
				local function insertTween(...)
					local tween = service.TweenService:Create(...)
					tweens[#tweens+1] = tween
					tween:Play()
				end
				insertTween(leftSide.Frame,sideTweenInfo,{Position = leftPos})
				insertTween(rightSide.Frame,sideTweenInfo,{Position = rightPos})
				insertTween(sidesGui.LeftToggle,sideTweenInfo,{Position = UDim2.new(0,#leftSide.Windows == 0 and -16 or 0,0,-36)})
				insertTween(sidesGui.RightToggle,sideTweenInfo,{Position = UDim2.new(1,#rightSide.Windows == 0 and 0 or -16,0,-36)})
			else
				leftSide.Frame.Position = leftPos
				rightSide.Frame.Position = rightPos
				sidesGui.LeftToggle.Position = UDim2.new(0,#leftSide.Windows == 0 and -16 or 0,0,-36)
				sidesGui.RightToggle.Position = UDim2.new(1,#rightSide.Windows == 0 and 0 or -16,0,-36)
			end
		end

		local function getSideFramePos(side)
			local leftHidden = #leftSide.Windows == 0 or leftSide.Hidden
			local rightHidden = #rightSide.Windows == 0 or rightSide.Hidden
			if side == leftSide then
				return (leftHidden and UDim2.new(0,-leftSide.Width-10,0,0) or UDim2.new(0,0,0,0))
			else
				return (rightHidden and UDim2.new(1,10,0,0) or UDim2.new(1,-rightSide.Width,0,0))
			end
		end

		local function sideResized(side)
			local currentPos = 0
			local sideFramePos = getSideFramePos(side)
			for i,v in pairs(side.Windows) do
				v.SizeX = side.Width
				v.GuiElems.Main.Size = UDim2.new(0,side.Width,0,v.SizeY)
				v.GuiElems.Main.Position = UDim2.new(sideFramePos.X.Scale,sideFramePos.X.Offset,0,currentPos)
				currentPos = currentPos + v.SizeY+4
			end
		end

		local function sideResizerHook(resizer,dir,side,pos)
			local pressing = false
			
			local mouse = Main.Mouse
			local windows = side.Windows

			resizer.MouseEnter:Connect(function() resizer.BackgroundColor3 = theme.MainColor2 end)
			resizer.MouseButton1Down:Connect(function() pressing = true resizer.BackgroundColor3 = theme.MainColor2 end)
			resizer.MouseButton1Up:Connect(function() pressing = false resizer.BackgroundColor3 = theme.Button end)


			resizer.InputBegan:Connect(function(input)
				if not side.Resizing and pressing then
					if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
						resizer.BackgroundColor3 = theme.MainColor2
					end 
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						local releaseEvent,mouseEvent

						local offX = mouse.X - resizer.AbsolutePosition.X
						local offY = mouse.Y - resizer.AbsolutePosition.Y

						side.Resizing = resizer
						resizer.BackgroundColor3 = theme.MainColor2

						releaseEvent = service.UserInputService.InputEnded:Connect(function(input)
							if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
								releaseEvent:Disconnect()
								mouseEvent:Disconnect()
								side.Resizing = false
								resizer.BackgroundColor3 = theme.Button
							end
						end)

						mouseEvent = service.UserInputService.InputChanged:Connect(function(input)
							if not resizer.Parent then
								releaseEvent:Disconnect()
								mouseEvent:Disconnect()
								side.Resizing = false
								return
							end
							if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
								if dir == "V" then
									local delta = input.Position.Y - resizer.AbsolutePosition.Y - offY

									if delta > 0 then
										local neededSize = delta
										for i = pos+1,#windows do
											local window = windows[i]
											local newSize = math.max(window.SizeY-neededSize,(window.MinY or 100))
											neededSize = neededSize - (window.SizeY - newSize)
											window.SizeY = newSize
										end
										windows[pos].SizeY = windows[pos].SizeY + math.max(0,delta-neededSize)
									else
										local neededSize = -delta
										for i = pos,1,-1 do
											local window = windows[i]
											local newSize = math.max(window.SizeY-neededSize,(window.MinY or 100))
											neededSize = neededSize - (window.SizeY - newSize)
											window.SizeY = newSize
										end
										windows[pos+1].SizeY = windows[pos+1].SizeY + math.max(0,-delta-neededSize)
									end

									updateSideFrames()
									sideResized(side)
								elseif dir == "H" then
									local maxWidth = math.max(300,sidesGui.AbsoluteSize.X-static.FreeWidth)
									local otherSide = (side == leftSide and rightSide or leftSide)
									local delta = input.Position.X - resizer.AbsolutePosition.X - offX
									delta = (side == leftSide and delta or -delta)

									local proposedSize = math.max(static.MinWidth,side.Width + delta)
									if proposedSize + otherSide.Width <= maxWidth then
										side.Width = proposedSize
									else
										local newOtherSize = maxWidth - proposedSize
										if newOtherSize >= static.MinWidth then
											side.Width = proposedSize
											otherSide.Width = newOtherSize
										else
											side.Width = maxWidth - static.MinWidth
											otherSide.Width = static.MinWidth
										end
									end

									updateSideFrames(true)
									sideResized(side)
									sideResized(otherSide)
								end
							end
						end)
					end
				end
			end)

			resizer.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch and side.Resizing ~= resizer then
					resizer.BackgroundColor3 = theme.Button
				end
			end)
		end

		local function renderSide(side,noTween) -- TODO: Use existing resizers
			local currentPos = 0
			local sideFramePos = getSideFramePos(side)
			local template = side.WindowResizer:Clone()
			for i,v in pairs(side.ResizeCons) do v:Disconnect() end
			for i,v in pairs(side.Frame:GetChildren()) do if v.Name == "WindowResizer" then v:Destroy() end end
			side.ResizeCons = {}
			side.Resizing = nil

			for i,v in pairs(side.Windows) do
				v.SidePos = i
				local isEnd = i == #side.Windows
				local size = UDim2.new(0,side.Width,0,v.SizeY)
				local pos = UDim2.new(sideFramePos.X.Scale,sideFramePos.X.Offset,0,currentPos)
				Lib.ShowGui(v.Gui)
				--v.GuiElems.Main:TweenSizeAndPosition(size,pos,Enum.EasingDirection.Out,Enum.EasingStyle.Quad,0.3,true)
				if noTween then
					v.GuiElems.Main.Size = size
					v.GuiElems.Main.Position = pos
				else
					local tween = service.TweenService:Create(v.GuiElems.Main,sideTweenInfo,{Size = size, Position = pos})
					tweens[#tweens+1] = tween
					tween:Play()
				end
				currentPos = currentPos + v.SizeY+4

				if not isEnd then
					local newTemplate = template:Clone()
					newTemplate.Position = UDim2.new(1,-side.Width,0,currentPos-4)
					side.ResizeCons[#side.ResizeCons+1] = v.Gui.Main:GetPropertyChangedSignal("Size"):Connect(function()
						newTemplate.Position = UDim2.new(1,-side.Width,0, v.GuiElems.Main.Position.Y.Offset + v.GuiElems.Main.Size.Y.Offset)
					end)
					side.ResizeCons[#side.ResizeCons+1] = v.Gui.Main:GetPropertyChangedSignal("Position"):Connect(function()
						newTemplate.Position = UDim2.new(1,-side.Width,0, v.GuiElems.Main.Position.Y.Offset + v.GuiElems.Main.Size.Y.Offset)
					end)
					sideResizerHook(newTemplate,"V",side,i)
					newTemplate.Parent = side.Frame
				end
			end

			--side.Frame.Back.Position = UDim2.new(0,0,0,0)
			--side.Frame.Back.Size = UDim2.new(0,side.Width,1,0)
		end

		local function updateSide(side,noTween)
			local oldHeight = 0
			local currentPos = 0
			local neededSize = 0
			local windows = side.Windows
			local height = sidesGui.AbsoluteSize.Y - (math.max(0,#windows - 1) * 4)

			for i,v in pairs(windows) do oldHeight = oldHeight + v.SizeY end
			for i,v in pairs(windows) do
				if i == #windows then
					v.SizeY = height-currentPos
					neededSize = math.max(0,(v.MinY or 100)-v.SizeY)
				else
					v.SizeY = math.max(math.floor(v.SizeY/oldHeight*height),v.MinY or 100)
				end
				currentPos = currentPos + v.SizeY
			end

			if neededSize > 0 then
				for i = #windows-1,1,-1 do
					local window = windows[i]
					local newSize = math.max(window.SizeY-neededSize,(window.MinY or 100))
					neededSize = neededSize - (window.SizeY - newSize)
					window.SizeY = newSize
				end
				local lastWindow = windows[#windows]
				lastWindow.SizeY = (lastWindow.MinY or 100)-neededSize
			end
			renderSide(side,noTween)
		end

		updateWindows = function(noTween)
			updateSideFrames(noTween)
			updateSide(leftSide,noTween)
			updateSide(rightSide,noTween)
			local count = 0
			for i = #visibleWindows,1,-1 do
				visibleWindows[i].Gui.DisplayOrder = displayOrderStart + count
				Lib.ShowGui(visibleWindows[i].Gui)
				count = count + 1
			end

			--[[local leftTweenPos = (#leftSide.Windows == 0 and UDim2.new(0,-leftSide.Width-5,0,0) or UDim2.new(0,0,0,0))
			leftSide.Frame:TweenPosition(leftTweenPos,Enum.EasingDirection.Out,Enum.EasingStyle.Quad,0.3,true)
			local rightTweenPos = (#rightSide.Windows == 0 and UDim2.new(1,5,0,0) or UDim2.new(1,-rightSide.Width,0,0))
			rightSide.Frame:TweenPosition(rightTweenPos,Enum.EasingDirection.Out,Enum.EasingStyle.Quad,0.3,true)]]
		end

		funcs.SetMinimized = function(self,set,mode)
			local oldVal = self.Minimized
			local newVal
			if set == nil then newVal = not self.Minimized else newVal = set end
			self.Minimized = newVal
			if not mode then mode = 1 end

			local resizeControls = self.GuiElems.ResizeControls
			local minimizeControls = {"North","NorthEast","NorthWest","South","SouthEast","SouthWest"}
			for i = 1,#minimizeControls do
				local control = resizeControls:FindFirstChild(minimizeControls[i])
				if control then control.Visible = not newVal end
			end

			if mode == 1 or mode == 2 then
				self:StopTweens()
				if mode == 1 then
					self.GuiElems.Main:TweenSize(UDim2.new(0,self.SizeX,0,newVal and 20 or self.SizeY),Enum.EasingDirection.Out,Enum.EasingStyle.Quart,0.25,true)
				else
					local maxY = sidesGui.AbsoluteSize.Y
					local newPos = UDim2.new(0,self.PosX,0,newVal and math.min(maxY-20,self.PosY + self.SizeY - 20) or math.max(0,self.PosY - self.SizeY + 20))

					self.GuiElems.Main:TweenPosition(newPos,Enum.EasingDirection.Out,Enum.EasingStyle.Quart,0.25,true)
					self.GuiElems.Main:TweenSize(UDim2.new(0,self.SizeX,0,newVal and 20 or self.SizeY),Enum.EasingDirection.Out,Enum.EasingStyle.Quart,0.25,true)
				end
				self.GuiElems.Minimize.ImageLabel.Image = newVal and "rbxassetid://5060023708" or "rbxassetid://5034768003"
			end

			if oldVal ~= newVal then
				if newVal then
					self.OnMinimize:Fire()
				else
					self.OnRestore:Fire()
				end
			end
		end

		funcs.Resize = function(self,sizeX,sizeY)
			self.SizeX = sizeX or self.SizeX
			self.SizeY = sizeY or self.SizeY
			if service.UserInputService.TouchEnabled and not self.Aligned then
				local camera=workspace.CurrentCamera
				if camera then
					local view=camera.ViewportSize
					self.SizeX=math.min(self.SizeX,math.max(160,view.X-20))
					self.SizeY=math.min(self.SizeY,math.max(120,view.Y-48))
				end
			end
			self.GuiElems.Main.Size = UDim2.new(0,self.SizeX,0,self.SizeY)
		end

		funcs.SetSize = funcs.Resize

		funcs.SetTitle = function(self,title)
			self.GuiElems.Title.Text = title
			if Main.BindUIText then Main.BindUIText(self.GuiElems.Title,title) end
		end

		funcs.SetResizable = function(self,val)
			self.Resizable = val
			self.GuiElems.ResizeControls.Visible = self.Resizable and self.ResizableInternal
		end

		funcs.SetResizableInternal = function(self,val)
			self.ResizableInternal = val
			self.GuiElems.ResizeControls.Visible = self.Resizable and self.ResizableInternal
		end

		funcs.SetAligned = function(self,val)
			self.Aligned = val
			self:SetResizableInternal(not val)
			self.GuiElems.Main.Active = not val
			self.GuiElems.Main.Outlines.Visible = not val
			if not val then
				for i,v in pairs(leftSide.Windows) do if v == self then table.remove(leftSide.Windows,i) break end end
				for i,v in pairs(rightSide.Windows) do if v == self then table.remove(rightSide.Windows,i) break end end
				if not table.find(visibleWindows,self) then table.insert(visibleWindows,1,self) end
				self.GuiElems.Minimize.ImageLabel.Image = "rbxassetid://5034768003"
				self.Side = nil
				updateWindows()
			else
				self:SetMinimized(false,3)
				for i,v in pairs(visibleWindows) do if v == self then table.remove(visibleWindows,i) break end end
				self.GuiElems.Minimize.ImageLabel.Image = "rbxassetid://5448127505"
			end
		end

		funcs.Add = function(self,obj,name)
			if type(obj) == "table" and obj.Gui and obj.Gui:IsA("GuiObject") then
				obj.Gui.Parent = self.ContentPane
			else
				obj.Parent = self.ContentPane
			end
			if name then self.Elements[name] = obj end
		end

		funcs.GetElement = function(self,obj,name)
			return self.Elements[name]
		end

		funcs.AlignTo = function(self,side,pos,size,silent)
			if table.find(side.Windows,self) or self.Closed then return end

			size = size or self.SizeY
			if size > 0 and size <= 1 then
				local totalSideHeight = 0
				for i,v in pairs(side.Windows) do totalSideHeight = totalSideHeight + v.SizeY end
				self.SizeY = (totalSideHeight > 0 and totalSideHeight * size * 2) or size
			else
				self.SizeY = (size > 0 and size or 100)
			end

			self:SetAligned(true)
			self.Side = side
			self.SizeX = side.Width
			self.Gui.DisplayOrder = sideDisplayOrder + 1
			for i,v in pairs(side.Windows) do v.Gui.DisplayOrder = sideDisplayOrder end
			pos = math.min(#side.Windows+1, pos or 1)
			self.SidePos = pos
			table.insert(side.Windows, pos, self)

			if not silent then
				side.Hidden = false
			end
			updateWindows(silent)
		end

		funcs.Close = function(self)
			self.Closed = true
			self:SetResizableInternal(false)

			Lib.FindAndRemove(leftSide.Windows,self)
			Lib.FindAndRemove(rightSide.Windows,self)
			Lib.FindAndRemove(visibleWindows,self)

			self.MinimizeAnim.Disable()
			self.CloseAnim.Disable()
			self.ClosedSide = self.Side
			self.Side = nil
			self.OnDeactivate:Fire()

			if not self.Aligned then
				self:StopTweens()
				local ti = TweenInfo.new(0.2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)

				local closeTime = tick()
				self.LastClose = closeTime

				self:DoTween(self.GuiElems.Main,ti,{Size = UDim2.new(0,self.SizeX,0,20)})
				self:DoTween(self.GuiElems.Title,ti,{TextTransparency = 1})
				self:DoTween(self.GuiElems.Minimize.ImageLabel,ti,{ImageTransparency = 1})
				self:DoTween(self.GuiElems.Close.ImageLabel,ti,{ImageTransparency = 1})
				Lib.FastWait(0.2)
				if closeTime ~= self.LastClose then return end

				self:DoTween(self.GuiElems.TopBar,ti,{BackgroundTransparency = 1})
				self:DoTween(self.GuiElems.Outlines,ti,{ImageTransparency = 1})
				Lib.FastWait(0.2)
				if closeTime ~= self.LastClose then return end
			end

			self.Aligned = false
			self.Gui.Parent = nil
			updateWindows(true)
		end
		
		funcs.Destroy = function(self)
			self.Closed = true
			self:SetResizableInternal(false)

			Lib.FindAndRemove(leftSide.Windows,self)
			Lib.FindAndRemove(rightSide.Windows,self)
			Lib.FindAndRemove(visibleWindows,self)

			self.MinimizeAnim.Disable()
			self.CloseAnim.Disable()
			self.ClosedSide = self.Side
			self.Side = nil
			self.OnDeactivate:Fire()

			if not self.Aligned then
				self:StopTweens()
				local ti = TweenInfo.new(0.2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)

				local closeTime = tick()
				self.LastClose = closeTime

				self:DoTween(self.GuiElems.Main,ti,{Size = UDim2.new(0,self.SizeX,0,20)})
				self:DoTween(self.GuiElems.Title,ti,{TextTransparency = 1})
				self:DoTween(self.GuiElems.Minimize.ImageLabel,ti,{ImageTransparency = 1})
				self:DoTween(self.GuiElems.Close.ImageLabel,ti,{ImageTransparency = 1})
				Lib.FastWait(0.2)
				if closeTime ~= self.LastClose then return end

				self:DoTween(self.GuiElems.TopBar,ti,{BackgroundTransparency = 1})
				self:DoTween(self.GuiElems.Outlines,ti,{ImageTransparency = 1})
				Lib.FastWait(0.2)
				if closeTime ~= self.LastClose then return end
			end

			self.Aligned = false
			--self.Gui.Parent = nil
			updateWindows(true)
			self.Gui:Destroy()
		end

		funcs.Hide = funcs.Close

		funcs.IsVisible = function(self)
			return not self.Closed and ((self.Side and not self.Side.Hidden) or not self.Side)
		end

		funcs.IsContentVisible = function(self)
			return self:IsVisible() and not self.Minimized
		end

		funcs.Focus = function(self)
			moveToTop(self)
		end

		funcs.MoveInBoundary = function(self)
			local posX,posY = self.PosX,self.PosY
			local maxX,maxY = sidesGui.AbsoluteSize.X,sidesGui.AbsoluteSize.Y
			posX = math.min(posX,maxX-self.SizeX)
			posY = math.min(posY,maxY-20)
			self.GuiElems.Main.Position = UDim2.new(0,posX,0,posY)
		end

		funcs.DoTween = function(self,...)
			local tween = service.TweenService:Create(...)
			self.Tweens[#self.Tweens+1] = tween
			tween:Play()
		end

		funcs.StopTweens = function(self)
			for i,v in pairs(self.Tweens) do
				v:Cancel()
			end
			self.Tweens = {}
		end

		funcs.Show = function(self,data)
			return static.ShowWindow(self,data)
		end

		funcs.ShowAndFocus = function(self,data)
			static.ShowWindow(self,data)
			service.RunService.RenderStepped:wait()
			self:Focus()
		end

		static.ShowWindow = function(window,data)
			data = data or {}
			local align = data.Align
			local pos = data.Pos
			local size = data.Size
			local targetSide = (align == "left" and leftSide) or (align == "right" and rightSide)

			if not window.Closed then
				if not window.Aligned then
					window:SetMinimized(false)
				elseif window.Side and not data.Silent then
					static.SetSideVisible(window.Side,true)
				end
				return
			end

			window.Closed = false
			window.LastClose = tick()
			window.GuiElems.Title.TextTransparency = 0
			window.GuiElems.Minimize.ImageLabel.ImageTransparency = 0
			window.GuiElems.Close.ImageLabel.ImageTransparency = 0
			window.GuiElems.TopBar.BackgroundTransparency = 0
			window.GuiElems.Outlines.ImageTransparency = 0
			window.GuiElems.Minimize.ImageLabel.Image = "rbxassetid://5034768003"
			window.GuiElems.Main.Active = true
			window.GuiElems.Main.Outlines.Visible = true
			window:SetMinimized(false,3)
			window:SetResizableInternal(true)
			window.MinimizeAnim.Enable()
			window.CloseAnim.Enable()

			if align then
				window:AlignTo(targetSide,pos,size,data.Silent)
			else
				if align == nil and window.ClosedSide then -- Regular open
					window:AlignTo(window.ClosedSide,window.SidePos,size,true)
					static.SetSideVisible(window.ClosedSide,true)
				else
					if table.find(visibleWindows,window) then return end

					-- TODO: make better
					window.GuiElems.Main.Size = UDim2.new(0,window.SizeX,0,20)
					local ti = TweenInfo.new(0.2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
					window:StopTweens()
					window:DoTween(window.GuiElems.Main,ti,{Size = UDim2.new(0,window.SizeX,0,window.SizeY)})

					window.SizeY = size or window.SizeY
					table.insert(visibleWindows,1,window)
					updateWindows()
				end
			end

			window.ClosedSide = nil
			window.OnActivate:Fire()
		end

		static.ToggleSide = function(name)
			local side = (name == "left" and leftSide or rightSide)
			side.Hidden = not side.Hidden
			for i,v in pairs(side.Windows) do
				if side.Hidden then
					v.OnDeactivate:Fire()
				else
					v.OnActivate:Fire()
				end
			end
			updateWindows()
		end

		static.SetSideVisible = function(s,vis)
			local side = (type(s) == "table" and s) or (s == "left" and leftSide or rightSide)
			side.Hidden = not vis
			for i,v in pairs(side.Windows) do
				if side.Hidden then
					v.OnDeactivate:Fire()
				else
					v.OnActivate:Fire()
				end
			end
			updateWindows()
		end

		static.Init = function()
			displayOrderStart = Main.DisplayOrders.Window
			sideDisplayOrder = Main.DisplayOrders.SideWindow

			sidesGui = Instance.new("ScreenGui")
			local leftFrame = create({
				{1,"Frame",{Active=true,Name="LeftSide",BackgroundColor3=Color3.new(0.17647059261799,0.17647059261799,0.17647059261799),BorderSizePixel=0,}},
				{2,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2549019753933,0.2549019753933,0.2549019753933),BorderSizePixel=0,Font=3,Name="Resizer",Parent={1},Size=UDim2.new(0,5,1,0),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{3,"Frame",{BackgroundColor3=Color3.new(0.14117647707462,0.14117647707462,0.14117647707462),BorderSizePixel=0,Name="Line",Parent={2},Position=UDim2.new(0,0,0,0),Size=UDim2.new(0,1,1,0),}},
				{4,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2549019753933,0.2549019753933,0.2549019753933),BorderSizePixel=0,Font=3,Name="WindowResizer",Parent={1},Position=UDim2.new(1,-300,0,0),Size=UDim2.new(1,0,0,4),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{5,"Frame",{BackgroundColor3=Color3.new(0.14117647707462,0.14117647707462,0.14117647707462),BorderSizePixel=0,Name="Line",Parent={4},Size=UDim2.new(1,0,0,1),}},
			})
			leftSide.Frame = leftFrame
			leftFrame.Position = UDim2.new(0,-leftSide.Width-10,0,0)
			leftSide.WindowResizer = leftFrame.WindowResizer
			leftFrame.WindowResizer.Parent = nil
			leftFrame.Parent = sidesGui

			local rightFrame = create({
				{1,"Frame",{Active=true,Name="RightSide",BackgroundColor3=Color3.new(0.17647059261799,0.17647059261799,0.17647059261799),BorderSizePixel=0,}},
				{2,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2549019753933,0.2549019753933,0.2549019753933),BorderSizePixel=0,Font=3,Name="Resizer",Parent={1},Size=UDim2.new(0,5,1,0),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{3,"Frame",{BackgroundColor3=Color3.new(0.14117647707462,0.14117647707462,0.14117647707462),BorderSizePixel=0,Name="Line",Parent={2},Position=UDim2.new(0,4,0,0),Size=UDim2.new(0,1,1,0),}},
				{4,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2549019753933,0.2549019753933,0.2549019753933),BorderSizePixel=0,Font=3,Name="WindowResizer",Parent={1},Position=UDim2.new(1,-300,0,0),Size=UDim2.new(1,0,0,4),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
				{5,"Frame",{BackgroundColor3=Color3.new(0.14117647707462,0.14117647707462,0.14117647707462),BorderSizePixel=0,Name="Line",Parent={4},Size=UDim2.new(1,0,0,1),}},
			})
			rightSide.Frame = rightFrame
			rightFrame.Position = UDim2.new(1,10,0,0)
			rightSide.WindowResizer = rightFrame.WindowResizer
			rightFrame.WindowResizer.Parent = nil
			rightFrame.Parent = sidesGui

			if Settings.Window.Transparency and Settings.Window.Transparency > 0 then
				leftSide.BackgroundTransparency = 1
				rightSide.BackgroundTransparency = 1

				leftFrame.BackgroundTransparency = 1
				rightFrame.BackgroundTransparency = 1
			end

			sideResizerHook(leftFrame.Resizer,"H",leftSide)
			sideResizerHook(rightFrame.Resizer,"H",rightSide)

			alignIndicator = Instance.new("ScreenGui")
			alignIndicator.DisplayOrder = Main.DisplayOrders.Core
			local indicator = Instance.new("Frame",alignIndicator)
			indicator.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
			indicator.BorderSizePixel = 0
			indicator.BackgroundTransparency = 0.8
			indicator.Name = "Indicator"
			local corner = Instance.new("UICorner",indicator)
			corner.CornerRadius = UDim.new(0,10)

			local leftToggle = create({{1,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.20392157137394,0.20392157137394,0.20392157137394),BorderColor3=Color3.new(0.14117647707462,0.14117647707462,0.14117647707462),BorderMode=2,Font=10,Name="LeftToggle",Position=UDim2.new(0,0,0,-36),Size=UDim2.new(0,16,0,36),Text="<",TextColor3=Color3.new(1,1,1),TextSize=14,}}})
			local rightToggle = leftToggle:Clone()
			rightToggle.Name = "RightToggle"
			rightToggle.Position = UDim2.new(1,-16,0,-36)
			Lib.ButtonAnim(leftToggle,{Mode = 2,PressColor = Color3.fromRGB(32,32,32)})
			Lib.ButtonAnim(rightToggle,{Mode = 2,PressColor = Color3.fromRGB(32,32,32)})

			leftToggle.MouseButton1Click:Connect(function()
				static.ToggleSide("left")
			end)

			rightToggle.MouseButton1Click:Connect(function()
				static.ToggleSide("right")
			end)

			leftToggle.Parent = sidesGui
			rightToggle.Parent = sidesGui

			sidesGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				local maxWidth = math.max(300,sidesGui.AbsoluteSize.X-static.FreeWidth)
				leftSide.Width = math.max(static.MinWidth,math.min(leftSide.Width,maxWidth-rightSide.Width))
				rightSide.Width = math.max(static.MinWidth,math.min(rightSide.Width,maxWidth-leftSide.Width))
				for i = 1,#visibleWindows do
					visibleWindows[i]:MoveInBoundary()
				end
				updateWindows(true)
			end)

			sidesGui.DisplayOrder = sideDisplayOrder - 1
			Lib.ShowGui(sidesGui)
			updateSideFrames()
		end

		local mt = {__index = funcs}
		static.new = function()
			local obj = setmetatable({
				Minimized = false,
				Dragging = false,
				Resizing = false,
				Aligned = false,
				Draggable = true,
				Resizable = true,
				ResizableInternal = true,
				Alignable = true,
				Closed = true,
				SizeX = 300,
				SizeY = 300,
				MinX = 200,
				MinY = 200,
				PosX = 0,
				PosY = 0,
				GuiElems = {},
				Tweens = {},
				Elements = {},
				OnActivate = Lib.Signal.new(),
				OnDeactivate = Lib.Signal.new(),
				OnMinimize = Lib.Signal.new(),
				OnRestore = Lib.Signal.new()
			},mt)
			obj.Gui = createGui(obj)
			return obj
		end

		return static
	end)()

	Lib.ContextMenu = (function()
		local funcs = {}
		local mouse

		local function createGui(self)
			local contextGui = create({
				{1,"ScreenGui",{DisplayOrder=1000000,Name="Context",ZIndexBehavior=1,}},
				{2,"Frame",{Active=true,BackgroundColor3=Color3.new(0.14117647707462,0.14117647707462,0.14117647707462),BorderColor3=Color3.new(0.14117647707462,0.14117647707462,0.14117647707462),Name="Main",Parent={1},Position=UDim2.new(0.5,-100,0.5,-150),Size=UDim2.new(0,200,0,100),}},
				{3,"UICorner",{CornerRadius=UDim.new(0,4),Parent={2},}},
				{4,"Frame",{BackgroundColor3=Color3.new(0.17647059261799,0.17647059261799,0.17647059261799),Name="Container",Parent={2},Position=UDim2.new(0,1,0,1),Size=UDim2.new(1,-2,1,-2),}},
				{5,"UICorner",{CornerRadius=UDim.new(0,4),Parent={4},}},
				{6,"ScrollingFrame",{Active=true,BackgroundColor3=Color3.new(0.20392157137394,0.20392157137394,0.20392157137394),BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.new(0,0,0,0),Name="List",Parent={4},Position=UDim2.new(0,2,0,2),ScrollBarImageColor3=Color3.new(0,0,0),ScrollBarThickness=4,Size=UDim2.new(1,-4,1,-4),VerticalScrollBarInset=1,}},
				{7,"UIListLayout",{Parent={6},SortOrder=2,}},
				{8,"Frame",{BackgroundColor3=Color3.new(0.20392157137394,0.20392157137394,0.20392157137394),BorderSizePixel=0,Name="SearchFrame",Parent={4},Size=UDim2.new(1,0,0,24),Visible=false,}},
				{9,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.1176470592618,0.1176470592618,0.1176470592618),BorderSizePixel=0,Name="SearchContainer",Parent={8},Position=UDim2.new(0,3,0,3),Size=UDim2.new(1,-6,0,18),}},
				{10,"TextBox",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="SearchBox",Parent={9},PlaceholderColor3=Color3.new(0.39215689897537,0.39215689897537,0.39215689897537),PlaceholderText="Search",Position=UDim2.new(0,4,0,0),Size=UDim2.new(1,-8,0,18),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,TextXAlignment=0,}},
				{11,"UICorner",{CornerRadius=UDim.new(0,2),Parent={9},}},
				{12,"Frame",{BackgroundColor3=Color3.new(0.14117647707462,0.14117647707462,0.14117647707462),BorderSizePixel=0,Name="Line",Parent={8},Position=UDim2.new(0,0,1,0),Size=UDim2.new(1,0,0,1),}},
				{13,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.20392157137394,0.20392157137394,0.20392157137394),BackgroundTransparency=1,BorderColor3=Color3.new(0.33725491166115,0.49019610881805,0.73725491762161),BorderSizePixel=0,Font=3,Name="Entry",Parent={1},Size=UDim2.new(1,0,0,22),Text="",TextSize=14,Visible=false,}},
				{14,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="EntryName",Parent={13},Position=UDim2.new(0,24,0,0),Size=UDim2.new(1,-24,1,0),Text="Duplicate",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{15,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Shortcut",Parent={13},Position=UDim2.new(0,24,0,0),Size=UDim2.new(1,-30,1,0),Text="Ctrl+D",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
				{16,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,ImageRectOffset=Vector2.new(304,0),ImageRectSize=Vector2.new(16,16),Name="Icon",Parent={13},Position=UDim2.new(0,2,0,3),ScaleType=4,Size=UDim2.new(0,16,0,16),}},
				{17,"UICorner",{CornerRadius=UDim.new(0,4),Parent={13},}},
				{18,"Frame",{BackgroundColor3=Color3.new(0.21568629145622,0.21568629145622,0.21568629145622),BackgroundTransparency=1,BorderSizePixel=0,Name="Divider",Parent={1},Position=UDim2.new(0,0,0,20),Size=UDim2.new(1,0,0,7),Visible=false,}},
				{19,"Frame",{BackgroundColor3=Color3.new(0.20392157137394,0.20392157137394,0.20392157137394),BorderSizePixel=0,Name="Line",Parent={18},Position=UDim2.new(0,0,0.5,0),Size=UDim2.new(1,0,0,1),}},
				{20,"TextLabel",{AnchorPoint=Vector2.new(0,0.5),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="DividerName",Parent={18},Position=UDim2.new(0,2,0.5,0),Size=UDim2.new(1,-4,1,0),Text="Objects",TextColor3=Color3.new(1,1,1),TextSize=14,TextTransparency=0.60000002384186,TextXAlignment=0,Visible=false,}}
			})

			self.GuiElems.Main = contextGui.Main
			self.GuiElems.List = contextGui.Main.Container.List
			self.GuiElems.Entry = contextGui.Entry
			self.GuiElems.Divider = contextGui.Divider
			self.GuiElems.SearchFrame = contextGui.Main.Container.SearchFrame
			self.GuiElems.SearchBar = self.GuiElems.SearchFrame.SearchContainer.SearchBox
			Lib.ViewportTextBox.convert(self.GuiElems.SearchBar)

			self.GuiElems.SearchBar:GetPropertyChangedSignal("Text"):Connect(function()
				local lower,find = string.lower,string.find
				local searchText = lower(self.GuiElems.SearchBar.Text)
				local items = self.Items
				local map = self.ItemToEntryMap

				if searchText ~= "" then
					local results = {}
					local count = 1
					for i = 1,#items do
						local item = items[i]
						local entry = map[item]
						if entry then
							if not item.Divider and (find(lower(item.Name),searchText,1,true) or (item.Localize and find(lower(Main.UIText(item.Name)),searchText,1,true))) then
								results[count] = item
								count = count + 1
							else
								entry.Visible = false
							end
						end
					end
					table.sort(results,function(a,b) return a.Name < b.Name end)
					for i = 1,#results do
						local entry = map[results[i]]
						entry.LayoutOrder = i
						entry.Visible = true
					end
				else
					for i = 1,#items do
						local entry = map[items[i]]
						if entry then entry.LayoutOrder = i entry.Visible = true end
					end
				end

				local toSize = self.GuiElems.List.UIListLayout.AbsoluteContentSize.Y + 6
				self.GuiElems.List.CanvasSize = UDim2.new(0,0,0,toSize-6)
			end)

			return contextGui
		end

		funcs.Add = function(self,item)
			local newItem = {
				Localize = item.Localize,
				Name = item.Name or "Item",
				Icon = item.Icon or "",
				Shortcut = item.Shortcut or "",
				OnClick = item.OnClick,
				OnHover = item.OnHover,
				Disabled = item.Disabled or false,
				DisabledIcon = item.DisabledIcon or "",
				IconMap = item.IconMap,
				OnRightClick = item.OnRightClick
			}
			
			newItem.DisabledIcon = newItem.Icon

			if self.QueuedDivider then
				local text = self.QueuedDividerText and #self.QueuedDividerText > 0 and self.QueuedDividerText
				self:AddDivider(text)
			end
			self.Items[#self.Items+1] = newItem
			self.Updated = nil
		end

		funcs.AddRegistered = function(self,name,disabled)
			if not self.Registered[name] then error(name.." is not registered") end

			if self.QueuedDivider then
				local text = self.QueuedDividerText and #self.QueuedDividerText > 0 and self.QueuedDividerText
				self:AddDivider(text)
			end
			self.Registered[name].Disabled = disabled
			self.Items[#self.Items+1] = self.Registered[name]
			self.Updated = nil
		end

		funcs.Register = function(self,name,item)
			self.Registered[name] = {
				Localize = true,
				Name = item.Name or "Item",
				Icon = item.Icon or "",
				Shortcut = item.Shortcut or "",
				OnClick = item.OnClick,
				OnHover = item.OnHover,
				DisabledIcon = item.DisabledIcon or "",
				IconMap = item.IconMap,
				OnRightClick = item.OnRightClick
			}
		end

		funcs.UnRegister = function(self,name)
			self.Registered[name] = nil
		end

		funcs.AddDivider = function(self,text)
			self.QueuedDivider = false
			local textWidth = text and service.TextService:GetTextSize(text,14,Enum.Font.SourceSans,Vector2.new(999999999,20)).X or nil
			table.insert(self.Items,{Divider = true, Text = text, TextSize = textWidth and textWidth+4})
			self.Updated = nil
		end

		funcs.QueueDivider = function(self,text)
			self.QueuedDivider = true
			self.QueuedDividerText = text or ""
		end

		funcs.Clear = function(self)
			self.Items = {}
			self.Updated = nil
		end

		funcs.Refresh = function(self)
			for i,v in pairs(self.GuiElems.List:GetChildren()) do
				if not v:IsA("UIListLayout") then
					v:Destroy()
				end
			end
			local map = {}
			self.ItemToEntryMap = map

			local dividerFrame = self.GuiElems.Divider
			local contextList = self.GuiElems.List
			local entryFrame = self.GuiElems.Entry
			local items = self.Items

			for i = 1,#items do
				local item = items[i]
				if item.Divider then
					local newDivider = dividerFrame:Clone()
					newDivider.Line.BackgroundColor3 = self.Theme.DividerColor
					if item.Text then
						newDivider.Size = UDim2.new(1,0,0,20)
						newDivider.Line.Position = UDim2.new(0,item.TextSize,0.5,0)
						newDivider.Line.Size = UDim2.new(1,-item.TextSize,0,1)
						newDivider.DividerName.TextColor3 = self.Theme.TextColor
						newDivider.DividerName.Text = Main.UIText(item.Text)
						newDivider.DividerName.Visible = true
					end
					newDivider.Visible = true
					map[item] = newDivider
					newDivider.Parent = contextList
				else
					local newEntry = entryFrame:Clone()
					newEntry.BackgroundColor3 = self.Theme.HighlightColor
					newEntry.EntryName.TextColor3 = self.Theme.TextColor
					newEntry.EntryName.Text = item.Localize and Main.UIText(item.Name) or item.Name
					newEntry.Shortcut.Text = item.Shortcut
					if item.Disabled then
						newEntry.EntryName.TextColor3 = Color3.new(150/255,150/255,150/255)
						newEntry.Shortcut.TextColor3 = Color3.new(150/255,150/255,150/255)
					end

					if self.Iconless then
						newEntry.EntryName.Position = UDim2.new(0,2,0,0)
						newEntry.EntryName.Size = UDim2.new(1,-4,0,20)
						newEntry.Icon.Visible = false
					else			
						local iconIndex
						if item.Disabled and item.DisabledIcon then
							iconIndex = item.DisabledIcon
						elseif item.Icon then
							iconIndex =  item.Icon
						end
						
						-- Explorer.MiscIcons:DisplayExplorerIcons(newEntry.Icon, iconIndex)
						if item.IconMap then
							if type(iconIndex) == "number" then
								item.IconMap:Display(newEntry.Icon, iconIndex)
							elseif type(iconIndex) == "string" then
								item.IconMap:DisplayByKey(newEntry.Icon, iconIndex)
							end
						elseif type(iconIndex) == "string" then
							newEntry.Icon.Image = iconIndex
						end
					end

					if not item.Disabled then
						if item.OnClick then
							newEntry.MouseButton1Click:Connect(function()
								item.OnClick(item.Name)
								if not item.NoHide then
									self:Hide()
								end
							end)
						end

						if item.OnRightClick then
							newEntry.MouseButton2Click:Connect(function()
								item.OnRightClick(item.Name)
								if not item.NoHide then
									self:Hide()
								end
							end)
						end
					end

					newEntry.InputBegan:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
							newEntry.BackgroundTransparency = 0
						end
					end)

					newEntry.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
							newEntry.BackgroundTransparency = 1
						end
					end)

					newEntry.Visible = true
					map[item] = newEntry
					newEntry.Parent = contextList
				end
			end
			self.Updated = true
		end

		funcs.Show = function(self,x,y)
			local elems = self.GuiElems
			elems.SearchFrame.Visible = self.SearchEnabled
			elems.List.Position = UDim2.new(0,2,0,2 + (self.SearchEnabled and 24 or 0))
			elems.List.Size = UDim2.new(1,-4,1,-4 - (self.SearchEnabled and 24 or 0))
			if self.SearchEnabled and self.ClearSearchOnShow then elems.SearchBar.Text = "" end
			self.GuiElems.List.CanvasPosition = Vector2.new(0,0)

			if not self.Updated or self.LastUILanguage ~= Main.GetUILanguage() then
				self.LastUILanguage = Main.GetUILanguage()
				self:Refresh()
			end

			-- Vars
			local reverseY = false
			local x,y = x or mouse.X, y or mouse.Y
			local maxX,maxY = mouse.ViewSizeX,mouse.ViewSizeY

			-- Position and show
			if x + self.Width > maxX then
				x = self.ReverseX and x - self.Width or maxX - self.Width
			end
			elems.Main.Position = UDim2.new(0,x,0,y)
			elems.Main.Size = UDim2.new(0,self.Width,0,0)
			self.Gui.DisplayOrder = Main.DisplayOrders.Menu
			Lib.ShowGui(self.Gui)

			-- Size adjustment
			local toSize = elems.List.UIListLayout.AbsoluteContentSize.Y + 6 -- Padding
			if self.MaxHeight and toSize > self.MaxHeight then
				elems.List.CanvasSize = UDim2.new(0,0,0,toSize-6)
				toSize = self.MaxHeight
			else
				elems.List.CanvasSize = UDim2.new(0,0,0,0)
			end
			if y + toSize > maxY then reverseY = true end

			-- Close event
			local closable
			if self.CloseEvent then self.CloseEvent:Disconnect() end
			self.CloseEvent = service.UserInputService.InputBegan:Connect(function(input)
				if not closable then return end

				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					if not Lib.CheckMouseInGui(elems.Main) then
						self.CloseEvent:Disconnect()
						self:Hide()
					end
				end
			end)

			-- Resize
			if reverseY then
				elems.Main.Position = UDim2.new(0,x,0,y-(self.ReverseYOffset or 0))
				local newY = y - toSize - (self.ReverseYOffset or 0)
				y = newY >= 0 and newY or 0
				elems.Main:TweenSizeAndPosition(UDim2.new(0,self.Width,0,toSize),UDim2.new(0,x,0,y),Enum.EasingDirection.Out,Enum.EasingStyle.Quart,0.2,true)
			else
				elems.Main:TweenSize(UDim2.new(0,self.Width,0,toSize),Enum.EasingDirection.Out,Enum.EasingStyle.Quart,0.2,true)
			end

			-- Close debounce
			Lib.FastWait()
			if self.SearchEnabled and self.FocusSearchOnShow then elems.SearchBar:CaptureFocus() end
			closable = true
		end

		funcs.Hide = function(self)
			self.Gui.Parent = nil
		end

		funcs.ApplyTheme = function(self,data)
			local theme = self.Theme
			theme.ContentColor = data.ContentColor or Settings.Theme.Menu
			theme.OutlineColor = data.OutlineColor or Settings.Theme.Menu
			theme.DividerColor = data.DividerColor or Settings.Theme.Outline2
			theme.TextColor = data.TextColor or Settings.Theme.Text
			theme.HighlightColor = data.HighlightColor or Settings.Theme.Main1

			self.GuiElems.Main.BackgroundColor3 = theme.OutlineColor
			self.GuiElems.Main.Container.BackgroundColor3 = theme.ContentColor
		end

		local mt = {__index = funcs}
		local function new()
			if not mouse then mouse = Main.Mouse or service.Players.LocalPlayer:GetMouse() end

			local obj = setmetatable({
				Width = 200,
				MaxHeight = nil,
				Iconless = false,
				SearchEnabled = false,
				ClearSearchOnShow = true,
				FocusSearchOnShow = true,
				Updated = false,
				QueuedDivider = false,
				QueuedDividerText = "",
				Items = {},
				Registered = {},
				GuiElems = {},
				Theme = {}
			},mt)
			obj.Gui = createGui(obj)
			obj:ApplyTheme({})
			return obj
		end

		return {new = new}
	end)()

	Lib.CodeFrame = (function()
		local funcs = {}

		local typeMap = {
			[1] = "String",
			[2] = "String",
			[3] = "String",
			[4] = "Comment",
			[5] = "Operator",
			[6] = "Number",
			[7] = "Keyword",
			[8] = "BuiltIn",
			[9] = "LocalMethod",
			[10] = "LocalProperty",
			[11] = "Nil",
			[12] = "Bool",
			[13] = "Function",
			[14] = "Local",
			[15] = "Self",
			[16] = "FunctionName",
			[17] = "Bracket"
		}

		local specialKeywordsTypes = {
			["nil"] = 11,
			["true"] = 12,
			["false"] = 12,
			["function"] = 13,
			["local"] = 14,
			["self"] = 15
		}

		local keywords = {
			["and"] = true,
			["break"] = true, 
			["do"] = true,
			["else"] = true,
			["elseif"] = true,
			["end"] = true,
			["false"] = true,
			["for"] = true,
			["function"] = true,
			["if"] = true,
			["in"] = true,
			["local"] = true,
			["nil"] = true,
			["not"] = true,
			["or"] = true,
			["repeat"] = true,
			["return"] = true,
			["then"] = true,
			["true"] = true,
			["until"] = true,
			["while"] = true,
			["plugin"] = true
		}

		local builtIns = {
			["delay"] = true,
			["elapsedTime"] = true,
			["require"] = true,
			["spawn"] = true,
			["tick"] = true,
			["time"] = true,
			["typeof"] = true,
			["UserSettings"] = true,
			["wait"] = true,
			["warn"] = true,
			["game"] = true,
			["shared"] = true,
			["script"] = true,
			["workspace"] = true,
			["assert"] = true,
			["collectgarbage"] = true,
			["error"] = true,
			["getfenv"] = true,
			["getmetatable"] = true,
			["ipairs"] = true,
			["loadstring"] = true,
			["newproxy"] = true,
			["next"] = true,
			["pairs"] = true,
			["pcall"] = true,
			["print"] = true,
			["rawequal"] = true,
			["rawget"] = true,
			["rawset"] = true,
			["select"] = true,
			["setfenv"] = true,
			["setmetatable"] = true,
			["tonumber"] = true,
			["tostring"] = true,
			["type"] = true,
			["unpack"] = true,
			["xpcall"] = true,
			["_G"] = true,
			["_VERSION"] = true,
			["coroutine"] = true,
			["debug"] = true,
			["math"] = true,
			["os"] = true,
			["string"] = true,
			["table"] = true,
			["bit32"] = true,
			["utf8"] = true,
			["Axes"] = true,
			["BrickColor"] = true,
			["CFrame"] = true,
			["Color3"] = true,
			["ColorSequence"] = true,
			["ColorSequenceKeypoint"] = true,
			["DockWidgetPluginGuiInfo"] = true,
			["Enum"] = true,
			["Faces"] = true,
			["Instance"] = true,
			["NumberRange"] = true,
			["NumberSequence"] = true,
			["NumberSequenceKeypoint"] = true,
			["PathWaypoint"] = true,
			["PhysicalProperties"] = true,
			["Random"] = true,
			["Ray"] = true,
			["Rect"] = true,
			["Region3"] = true,
			["Region3int16"] = true,
			["TweenInfo"] = true,
			["UDim"] = true,
			["UDim2"] = true,
			["Vector2"] = true,
			["Vector2int16"] = true,
			["Vector3"] = true,
			["Vector3int16"] = true,

			["getgenv"] = true,
			["getrenv"] = true,
			["getsenv"] = true,
			["getgc"] = true,
			["getreg"] = true,
			["filtergc"] = true,
			["saveinstave"] = true,
			["decompile"] = true,
			["syn"] = true,
			["getupvalue"] = true,
			["getupvalues"] = true,
			["setupvalue"] = true,
			["getstack"] = true,
			["setstack"] = true,
			["getconstants"] = true,
			["getconstant"] = true,
			["setconstant"] = true,
			["getproto"] = true,
			["getprotos"] = true,
			["checkcaller"] = true,
			["clonefunction"] = true,
			["cloneref"] = true,
			["getfunctionhash"] = true,
			["gethwid"] = true,
			["hookfunction"] = true,
			["hookmetamethod"] = true,
			["iscclosure"] = true,
			["islclosure"] = true,
			["newcclosure"] = true,
			["isexecutorclosure"] = true,
			["restorefunction"] = true,
			["crypt"] = true,
			["Drawing"] = true,

		}

		local builtInInited = false

		local richReplace = {
			["'"] = "&apos;",
			["\""] = "&quot;",
			["<"] = "&lt;",
			[">"] = "&gt;",
			["&"] = "&amp;"
		}

		local tabSub = "\205"
		local tabReplacement = (" %s%s "):format(tabSub,tabSub)

		local tabJumps = {
			[("[^%s] %s"):format(tabSub,tabSub)] = 0,
			[(" %s%s"):format(tabSub,tabSub)] = -1,
			[("%s%s "):format(tabSub,tabSub)] = 2,
			[("%s [^%s]"):format(tabSub,tabSub)] = 1,
		}

		local tweenService = service.TweenService
		local lineTweens = {}

		local function initBuiltIn()
			local env = getfenv()
			local type = type
			local tostring = tostring
			for name,_ in next,builtIns do
				local envVal = env[name]
				if type(envVal) == "table" then
					local items = {}
					for i,v in next,envVal do
						items[i] = true
					end
					builtIns[name] = items
				end
			end

			local enumEntries = {}
			local enums = Enum:GetEnums()
			for i = 1,#enums do
				enumEntries[tostring(enums[i])] = true
			end
			builtIns["Enum"] = enumEntries

			builtInInited = true
		end

		local function setupEditBox(obj)
			local editBox = obj.GuiElems.EditBox

			editBox.Focused:Connect(function()
				obj:ConnectEditBoxEvent()
				obj.Editing = true
			end)

			editBox.FocusLost:Connect(function()
				obj:DisconnectEditBoxEvent()
				obj.Editing = false
			end)

			editBox:GetPropertyChangedSignal("Text"):Connect(function()
				local text = editBox.Text
				if #text == 0 or obj.EditBoxCopying then return end
				editBox.Text = ""
				obj:AppendText(text)
			end)
		end

		local function setupMouseSelection(obj)
			local mouse = plr:GetMouse()
			local codeFrame = obj.GuiElems.LinesFrame
			local lines = obj.Lines

			Lib.TouchGesture.bind(codeFrame, service.UserInputService, {
				begin = function() return {x=obj.ViewX,y=obj.ViewY} end,
				pan = function(dx,dy,start)
					obj:ScrollDelta(start.x-obj.ViewX-math.round(dx/math.ceil(obj.FontSize/2)),start.y-obj.ViewY-math.round(dy/obj.FontSize))
				end,
				tap = function(input)
					obj:ResetSelection(true)
					obj:SetEditing(true,input)
					obj.FloatCursorX=obj.CursorX
					obj:Refresh()
				end
			})
			codeFrame.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputState == Enum.UserInputState.Begin then
					local fontSizeX,fontSizeY = math.ceil(obj.FontSize/2),obj.FontSize

					local relX = mouse.X - codeFrame.AbsolutePosition.X
					local relY = mouse.Y - codeFrame.AbsolutePosition.Y
					local selX = math.round(relX / fontSizeX) + obj.ViewX
					local selY = math.floor(relY / fontSizeY) + obj.ViewY
					local releaseEvent,mouseEvent,scrollEvent
					local scrollPowerV,scrollPowerH = 0,0
					selY = math.min(#lines-1,selY)
					local relativeLine = lines[selY+1] or ""
					selX = math.min(#relativeLine, selX + obj:TabAdjust(selX,selY))

					obj.SelectionRange = {{-1,-1},{-1,-1}}
					obj:MoveCursor(selX,selY)
					obj.FloatCursorX = selX

					local function updateSelection()
						local relX = mouse.X - codeFrame.AbsolutePosition.X
						local relY = mouse.Y - codeFrame.AbsolutePosition.Y
						local sel2X = math.max(0,math.round(relX / fontSizeX) + obj.ViewX)
						local sel2Y = math.max(0,math.floor(relY / fontSizeY) + obj.ViewY)

						sel2Y = math.min(#lines-1,sel2Y)
						local relativeLine = lines[sel2Y+1] or ""
						sel2X = math.min(#relativeLine, sel2X + obj:TabAdjust(sel2X,sel2Y))

						if sel2Y < selY or (sel2Y == selY and sel2X < selX) then
							obj.SelectionRange = {{sel2X,sel2Y},{selX,selY}}
						else						
							obj.SelectionRange = {{selX,selY},{sel2X,sel2Y}}
						end

						obj:MoveCursor(sel2X,sel2Y)
						obj.FloatCursorX = sel2X
						obj:Refresh()
					end

					releaseEvent = service.UserInputService.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 then
							releaseEvent:Disconnect()
							mouseEvent:Disconnect()
							scrollEvent:Disconnect()
							obj:SetCopyableSelection()
							--updateSelection()
						end
					end)

					mouseEvent = service.UserInputService.InputChanged:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseMovement then
							local upDelta = mouse.Y - codeFrame.AbsolutePosition.Y
							local downDelta = mouse.Y - codeFrame.AbsolutePosition.Y - codeFrame.AbsoluteSize.Y
							local leftDelta = mouse.X - codeFrame.AbsolutePosition.X
							local rightDelta = mouse.X - codeFrame.AbsolutePosition.X - codeFrame.AbsoluteSize.X
							scrollPowerV = 0
							scrollPowerH = 0
							if downDelta > 0 then
								scrollPowerV = math.floor(downDelta*0.05) + 1
							elseif upDelta < 0 then
								scrollPowerV = math.ceil(upDelta*0.05) - 1
							end
							if rightDelta > 0 then
								scrollPowerH = math.floor(rightDelta*0.05) + 1
							elseif leftDelta < 0 then
								scrollPowerH = math.ceil(leftDelta*0.05) - 1
							end
							updateSelection()
						end
					end)

					scrollEvent = game:GetService("RunService").RenderStepped:Connect(function()
						if scrollPowerV ~= 0 or scrollPowerH ~= 0 then
							obj:ScrollDelta(scrollPowerH,scrollPowerV)
							updateSelection()
						end
					end)

					obj:Refresh()
				end
			end)
		end

		local function makeFrame(obj)
			local frame = create({
				{1,"Frame",{BackgroundColor3=Color3.new(0.15686275064945,0.15686275064945,0.15686275064945),BorderSizePixel = 0,Position=UDim2.new(0.5,-300,0.5,-200),Size=UDim2.new(0,600,0,400),}},
			})

			if Settings.Window.Transparency and Settings.Window.Transparency > 0 then
				frame.BackgroundTransparency = 0.5
			end

			local elems = {}

			local linesFrame = Instance.new("Frame")
			linesFrame.Name = "Lines"
			linesFrame.BackgroundTransparency = 1
			linesFrame.Size = UDim2.new(1,0,1,0)
			linesFrame.ClipsDescendants = true
			linesFrame.Parent = frame

			local lineNumbersLabel = Instance.new("TextLabel")
			lineNumbersLabel.Name = "LineNumbers"
			lineNumbersLabel.BackgroundTransparency = 1
			lineNumbersLabel.Font = Enum.Font.Code
			lineNumbersLabel.TextXAlignment = Enum.TextXAlignment.Right
			lineNumbersLabel.TextYAlignment = Enum.TextYAlignment.Top
			lineNumbersLabel.ClipsDescendants = true
			lineNumbersLabel.RichText = true
			lineNumbersLabel.Parent = frame

			local cursor = Instance.new("Frame")
			cursor.Name = "Cursor"
			cursor.BackgroundColor3 = Color3.fromRGB(220,220,220)
			cursor.BorderSizePixel = 0
			cursor.Parent = frame

			local editBox = Instance.new("TextBox")
			editBox.Name = "EditBox"
			editBox.MultiLine = true
			editBox.Visible = false
			editBox.Parent = frame

			lineTweens.Invis = tweenService:Create(cursor,TweenInfo.new(0.4,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{BackgroundTransparency = 1})
			lineTweens.Vis = tweenService:Create(cursor,TweenInfo.new(0.2,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{BackgroundTransparency = 0})

			elems.LinesFrame = linesFrame
			elems.LineNumbersLabel = lineNumbersLabel
			elems.Cursor = cursor
			elems.EditBox = editBox
			elems.ScrollCorner = create({{1,"Frame",{BackgroundColor3=Color3.new(0.15686275064945,0.15686275064945,0.15686275064945),BorderSizePixel=0,Name="ScrollCorner",Position=UDim2.new(1,-16,1,-16),Size=UDim2.new(0,16,0,16),Visible=false,}}})

			elems.ScrollCorner.Parent = frame
			linesFrame.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputState == Enum.UserInputState.Begin then
					obj:SetEditing(true,input)
				end
			end)

			obj.Frame = frame
			obj.Gui = frame
			obj.GuiElems = elems
			setupEditBox(obj)
			setupMouseSelection(obj)

			return frame
		end

		funcs.GetSelectionText = function(self)
			if not self:IsValidRange() then return "" end

			local selectionRange = self.SelectionRange
			local selX,selY = selectionRange[1][1], selectionRange[1][2]
			local sel2X,sel2Y = selectionRange[2][1], selectionRange[2][2]
			local deltaLines = sel2Y-selY
			local lines = self.Lines

			if not lines[selY+1] or not lines[sel2Y+1] then return "" end

			if deltaLines == 0 then
				return self:ConvertText(lines[selY+1]:sub(selX+1,sel2X), false)
			end

			local leftSub = lines[selY+1]:sub(selX+1)
			local rightSub = lines[sel2Y+1]:sub(1,sel2X)

			local result = leftSub.."\n" 
			for i = selY+1,sel2Y-1 do
				result = result..lines[i+1].."\n"
			end
			result = result..rightSub

			return self:ConvertText(result,false)
		end

		funcs.SetCopyableSelection = function(self)
			local text = self:GetSelectionText()
			local editBox = self.GuiElems.EditBox

			self.EditBoxCopying = true
			editBox.Text = text
			editBox.SelectionStart = 1
			editBox.CursorPosition = #editBox.Text + 1
			self.EditBoxCopying = false
		end

		funcs.ConnectEditBoxEvent = function(self)
			if self.EditBoxEvent then
				self.EditBoxEvent:Disconnect()
			end

			self.EditBoxEvent = service.UserInputService.InputBegan:Connect(function(input)
				if input.UserInputType ~= Enum.UserInputType.Keyboard then return end

				local keycodes = Enum.KeyCode
				local keycode = input.KeyCode

				local function setupMove(key,func)
					local endCon,finished
					endCon = service.UserInputService.InputEnded:Connect(function(input)
						if input.KeyCode ~= key then return end
						endCon:Disconnect()
						finished = true
					end)
					func()
					Lib.FastWait(0.5)
					while not finished do func() Lib.FastWait(0.03) end
				end

				if keycode == keycodes.Down then
					setupMove(keycodes.Down,function()
						self.CursorX = self.FloatCursorX
						self.CursorY = self.CursorY + 1
						self:UpdateCursor()
						self:JumpToCursor()
					end)
				elseif keycode == keycodes.Up then
					setupMove(keycodes.Up,function()
						self.CursorX = self.FloatCursorX
						self.CursorY = self.CursorY - 1
						self:UpdateCursor()
						self:JumpToCursor()
					end)
				elseif keycode == keycodes.Left then
					setupMove(keycodes.Left,function()
						local line = self.Lines[self.CursorY+1] or ""
						self.CursorX = self.CursorX - 1 - (line:sub(self.CursorX-3,self.CursorX) == tabReplacement and 3 or 0)
						if self.CursorX < 0 then
							self.CursorY = self.CursorY - 1
							local line2 = self.Lines[self.CursorY+1] or ""
							self.CursorX = #line2
						end
						self.FloatCursorX = self.CursorX
						self:UpdateCursor()
						self:JumpToCursor()
					end)
				elseif keycode == keycodes.Right then
					setupMove(keycodes.Right,function()
						local line = self.Lines[self.CursorY+1] or ""
						self.CursorX = self.CursorX + 1 + (line:sub(self.CursorX+1,self.CursorX+4) == tabReplacement and 3 or 0)
						if self.CursorX > #line then
							self.CursorY = self.CursorY + 1
							self.CursorX = 0
						end
						self.FloatCursorX = self.CursorX
						self:UpdateCursor()
						self:JumpToCursor()
					end)
				elseif keycode == keycodes.Backspace then
					setupMove(keycodes.Backspace,function()
						local startRange,endRange
						if self:IsValidRange() then
							startRange = self.SelectionRange[1]
							endRange = self.SelectionRange[2]
						else
							endRange = {self.CursorX,self.CursorY}
						end

						if not startRange then
							local line = self.Lines[self.CursorY+1] or ""
							self.CursorX = self.CursorX - 1 - (line:sub(self.CursorX-3,self.CursorX) == tabReplacement and 3 or 0)
							if self.CursorX < 0 then
								self.CursorY = self.CursorY - 1
								local line2 = self.Lines[self.CursorY+1] or ""
								self.CursorX = #line2
							end
							self.FloatCursorX = self.CursorX
							self:UpdateCursor()

							startRange = startRange or {self.CursorX,self.CursorY}
						end

						self:DeleteRange({startRange,endRange},false,true)
						self:ResetSelection(true)
						self:JumpToCursor()
					end)
				elseif keycode == keycodes.Delete then
					setupMove(keycodes.Delete,function()
						local startRange,endRange
						if self:IsValidRange() then
							startRange = self.SelectionRange[1]
							endRange = self.SelectionRange[2]
						else
							startRange = {self.CursorX,self.CursorY}
						end

						if not endRange then
							local line = self.Lines[self.CursorY+1] or ""
							local endCursorX = self.CursorX + 1 + (line:sub(self.CursorX+1,self.CursorX+4) == tabReplacement and 3 or 0)
							local endCursorY = self.CursorY
							if endCursorX > #line then
								endCursorY = endCursorY + 1
								endCursorX = 0
							end
							self:UpdateCursor()

							endRange = endRange or {endCursorX,endCursorY}
						end

						self:DeleteRange({startRange,endRange},false,true)
						self:ResetSelection(true)
						self:JumpToCursor()
					end)
				elseif service.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
					if keycode == keycodes.A then
						self.SelectionRange = {{0,0},{#self.Lines[#self.Lines],#self.Lines-1}}
						self:SetCopyableSelection()
						self:Refresh()
					end
				end
			end)
		end

		funcs.DisconnectEditBoxEvent = function(self)
			if self.EditBoxEvent then
				self.EditBoxEvent:Disconnect()
			end
		end

		funcs.ResetSelection = function(self,norefresh)
			self.SelectionRange = {{-1,-1},{-1,-1}}
			if not norefresh then self:Refresh() end
		end

		funcs.IsValidRange = function(self,range)
			local selectionRange = range or self.SelectionRange
			local selX,selY = selectionRange[1][1], selectionRange[1][2]
			local sel2X,sel2Y = selectionRange[2][1], selectionRange[2][2]

			if selX == -1 or (selX == sel2X and selY == sel2Y) then return false end

			return true
		end

		funcs.DeleteRange = function(self,range,noprocess,updatemouse)
			range = range or self.SelectionRange
			if not self:IsValidRange(range) then return end

			local lines = self.Lines
			local selX,selY = range[1][1], range[1][2]
			local sel2X,sel2Y = range[2][1], range[2][2]
			local deltaLines = sel2Y-selY

			if not lines[selY+1] or not lines[sel2Y+1] then return end

			local leftSub = lines[selY+1]:sub(1,selX)
			local rightSub = lines[sel2Y+1]:sub(sel2X+1)
			lines[selY+1] = leftSub..rightSub

			local remove = table.remove
			for i = 1,deltaLines do
				remove(lines,selY+2)
			end

			if range == self.SelectionRange then self.SelectionRange = {{-1,-1},{-1,-1}} end
			if updatemouse then
				self.CursorX = selX
				self.CursorY = selY
				self:UpdateCursor()
			end

			if not noprocess then
				self:ProcessTextChange()
			end
		end

		funcs.AppendText = function(self,text)
			self:DeleteRange(nil,true,true)
			local lines,cursorX,cursorY = self.Lines,self.CursorX,self.CursorY
			local line = lines[cursorY+1]
			local before = line:sub(1,cursorX)
			local after = line:sub(cursorX+1)

			text = text:gsub("\r\n","\n")
			text = self:ConvertText(text,true) -- Tab Convert

			local textLines = text:split("\n")
			local insert = table.insert

			for i = 1,#textLines do
				local linePos = cursorY+i
				if i > 1 then insert(lines,linePos,"") end

				local textLine = textLines[i]
				local newBefore = (i == 1 and before or "")
				local newAfter = (i == #textLines and after or "")

				lines[linePos] = newBefore..textLine..newAfter
			end

			if #textLines > 1 then cursorX = 0 end

			self:ProcessTextChange()
			self.CursorX = cursorX + #textLines[#textLines]
			self.CursorY = cursorY + #textLines-1
			self:UpdateCursor()
		end

		funcs.ScrollDelta = function(self,x,y)
			self.ScrollV:ScrollTo(self.ScrollV.Index + y)
			self.ScrollH:ScrollTo(self.ScrollH.Index + x)
		end

		-- x and y starts at 0
		funcs.TabAdjust = function(self,x,y)
			local lines = self.Lines
			local line = lines[y+1]
			x=x+1

			if line then
				local left = line:sub(x-1,x-1)
				local middle = line:sub(x,x)
				local right = line:sub(x+1,x+1)
				local selRange = (#left > 0 and left or " ") .. (#middle > 0 and middle or " ") .. (#right > 0 and right or " ")

				for i,v in pairs(tabJumps) do
					if selRange:find(i) then
						return v
					end
				end
			end
			return 0
		end

		funcs.SetEditing = function(self,on,input)			
			self:UpdateCursor(input)

			if on then
				if self.Editable then
					self.GuiElems.EditBox.Text = ""
					self.GuiElems.EditBox:CaptureFocus()
				end
			else
				self.GuiElems.EditBox:ReleaseFocus()
			end
		end

		funcs.CursorAnim = function(self,on)
			local cursor = self.GuiElems.Cursor
			local animTime = tick()
			self.LastAnimTime = animTime

			if not on then return end

			lineTweens.Invis:Cancel()
			lineTweens.Vis:Cancel()
			cursor.BackgroundTransparency = 0

			coroutine.wrap(function()
				while self.Editable do
					Lib.FastWait(0.5)
					if self.LastAnimTime ~= animTime then return end
					lineTweens.Invis:Play()
					Lib.FastWait(0.4)
					if self.LastAnimTime ~= animTime then return end
					lineTweens.Vis:Play()
					Lib.FastWait(0.2)
				end
			end)()
		end

		funcs.MoveCursor = function(self,x,y)
			self.CursorX = x
			self.CursorY = y
			self:UpdateCursor()
			self:JumpToCursor()
		end

		funcs.JumpToCursor = function(self)
			self:Refresh()
		end

		funcs.UpdateCursor = function(self,input)
			local linesFrame = self.GuiElems.LinesFrame
			local cursor = self.GuiElems.Cursor			
			local hSize = math.max(0,linesFrame.AbsoluteSize.X)
			local vSize = math.max(0,linesFrame.AbsoluteSize.Y)
			local maxLines = math.ceil(vSize / self.FontSize)
			local maxCols = math.ceil(hSize / math.ceil(self.FontSize/2))
			local viewX,viewY = self.ViewX,self.ViewY
			local totalLinesStr = tostring(#self.Lines)
			local fontWidth = math.ceil(self.FontSize / 2)
			local linesOffset = #totalLinesStr*fontWidth + 4*fontWidth

			if input then
				local linesFrame = self.GuiElems.LinesFrame
				local frameX,frameY = linesFrame.AbsolutePosition.X,linesFrame.AbsolutePosition.Y
				local mouseX,mouseY = input.Position.X,input.Position.Y
				local fontSizeX,fontSizeY = math.ceil(self.FontSize/2),self.FontSize

				self.CursorX = self.ViewX + math.round((mouseX - frameX) / fontSizeX)
				self.CursorY = self.ViewY + math.floor((mouseY - frameY) / fontSizeY)
			end

			local cursorX,cursorY = self.CursorX,self.CursorY

			local line = self.Lines[cursorY+1] or ""
			if cursorX > #line then cursorX = #line
			elseif cursorX < 0 then cursorX = 0 end

			if cursorY >= #self.Lines then
				cursorY = math.max(0,#self.Lines-1)
			elseif cursorY < 0 then
				cursorY = 0
			end

			cursorX = cursorX + self:TabAdjust(cursorX,cursorY)

			-- Update modified
			self.CursorX = cursorX
			self.CursorY = cursorY

			local cursorVisible = (cursorX >= viewX) and (cursorY >= viewY) and (cursorX <= viewX + maxCols) and (cursorY <= viewY + maxLines)
			if cursorVisible then
				local offX = (cursorX - viewX)
				local offY = (cursorY - viewY)
				cursor.Position = UDim2.new(0,linesOffset + offX*math.ceil(self.FontSize/2) - 1,0,offY*self.FontSize)
				cursor.Size = UDim2.new(0,1,0,self.FontSize+2)
				cursor.Visible = true
				self:CursorAnim(true)
			else
				cursor.Visible = false
			end
		end

		funcs.MapNewLines = function(self)
			local newLines = {}
			local count = 1
			local text = self.Text
			local find = string.find
			local init = 1

			local pos = find(text,"\n",init,true)
			while pos do
				newLines[count] = pos
				count = count + 1
				init = pos + 1
				pos = find(text,"\n",init,true)
			end

			self.NewLines = newLines
		end

		funcs.PreHighlight = function(self)
			local start = tick()
			local text = self.Text:gsub("\\\\","  ")
			--print("BACKSLASH SUB",tick()-start)
			local textLen = #text
			local found = {}
			local foundMap = {}
			local extras = {}
			local find = string.find
			local sub = string.sub
			self.ColoredLines = {}

			local function findAll(str,pattern,typ,raw)
				local count = #found+1
				local init = 1
				local x,y,extra = find(str,pattern,init,raw)
				while x do
					found[count] = x
					foundMap[x] = typ
					if extra then
						extras[x] = extra
					end

					count = count+1
					init = y+1
					x,y,extra = find(str,pattern,init,raw)
				end
			end
			local start = tick()
			findAll(text,'"',1,true)
			findAll(text,"'",2,true)
			findAll(text,"%[(=*)%[",3)
			findAll(text,"--",4,true)
			table.sort(found)

			local newLines = self.NewLines
			local curLine = 0
			local lineTableCount = 1
			local lineStart = 0
			local lineEnd = 0
			local lastEnding = 0
			local foundHighlights = {}

			for i = 1,#found do
				local pos = found[i]
				if pos <= lastEnding then continue end

				local ending = pos
				local typ = foundMap[pos]
				if typ == 1 then
					ending = find(text,'"',pos+1,true)
					while ending and sub(text,ending-1,ending-1) == "\\" do
						ending = find(text,'"',ending+1,true)
					end
					if not ending then ending = textLen end
				elseif typ == 2 then
					ending = find(text,"'",pos+1,true)
					while ending and sub(text,ending-1,ending-1) == "\\" do
						ending = find(text,"'",ending+1,true)
					end
					if not ending then ending = textLen end
				elseif typ == 3 then
					_,ending = find(text,"]"..extras[pos].."]",pos+1,true)
					if not ending then ending = textLen end
				elseif typ == 4 then
					local ahead = foundMap[pos+2]

					if ahead == 3 then
						_,ending = find(text,"]"..extras[pos+2].."]",pos+1,true)
						if not ending then ending = textLen end
					else
						ending = find(text,"\n",pos+1,true) or textLen
					end
				end

				while pos > lineEnd do
					curLine = curLine + 1
					--lineTableCount = 1
					lineEnd = newLines[curLine] or textLen+1
				end
				while true do
					local lineTable = foundHighlights[curLine]
					if not lineTable then lineTable = {} foundHighlights[curLine] = lineTable end
					lineTable[pos] = {typ,ending}
					--lineTableCount = lineTableCount + 1

					if ending > lineEnd then
						curLine = curLine + 1
						lineEnd = newLines[curLine] or textLen+1
					else
						break
					end
				end

				lastEnding = ending
				--if i < 200 then print(curLine) end
			end
			self.PreHighlights = foundHighlights
			--print(tick()-start)
			--print(#found,curLine)
		end

		funcs.HighlightLine = function(self,line)
			local cached = self.ColoredLines[line]
			if cached then return cached end

			local sub = string.sub
			local find = string.find
			local match = string.match
			local highlights = {}
			local preHighlights = self.PreHighlights[line] or {}
			local lineText = self.Lines[line] or ""
			local lineLen = #lineText
			local lastEnding = 0
			local currentType = 0
			local lastWord = nil
			local wordBeginsDotted = false
			local funcStatus = 0
			local lineStart = self.NewLines[line-1] or 0

			local preHighlightMap = {}
			for pos,data in next,preHighlights do
				local relativePos = pos-lineStart
				if relativePos < 1 then
					currentType = data[1]
					lastEnding = data[2] - lineStart
					--warn(pos,data[2])
				else
					preHighlightMap[relativePos] = {data[1],data[2]-lineStart}
				end
			end

			for col = 1,#lineText do
				if col <= lastEnding then highlights[col] = currentType continue end

				local pre = preHighlightMap[col]
				if pre then
					currentType = pre[1]
					lastEnding = pre[2]
					highlights[col] = currentType
					wordBeginsDotted = false
					lastWord = nil
					funcStatus = 0
				else
					local char = sub(lineText,col,col)
					if find(char,"[%a_]") then
						local word = match(lineText,"[%a%d_]+",col)
						local wordType = (keywords[word] and 7) or (builtIns[word] and 8)

						lastEnding = col+#word-1

						if wordType ~= 7 then
							if wordBeginsDotted then
								local prevBuiltIn = lastWord and builtIns[lastWord]
								wordType = (prevBuiltIn and type(prevBuiltIn) == "table" and prevBuiltIn[word] and 8) or 10
							end

							if wordType ~= 8 then
								local x,y,br = find(lineText,"^%s*([%({\"'])",lastEnding+1)
								if x then
									wordType = (funcStatus > 0 and br == "(" and 16) or 9
									funcStatus = 0
								end
							end
						else
							wordType = specialKeywordsTypes[word] or wordType
							funcStatus = (word == "function" and 1 or 0)
						end

						lastWord = word
						wordBeginsDotted = false
						if funcStatus > 0 then funcStatus = 1 end

						if wordType then
							currentType = wordType
							highlights[col] = currentType
						else
							currentType = nil
						end
					elseif find(char,"%p") then
						local isDot = (char == ".")
						local isNum = isDot and find(sub(lineText,col+1,col+1),"%d")
						highlights[col] = (isNum and 6 or 5)

						if not isNum then
							local dotStr = isDot and match(lineText,"%.%.?%.?",col)
							if dotStr and #dotStr > 1 then
								currentType = 5
								lastEnding = col+#dotStr-1
								wordBeginsDotted = false
								lastWord = nil
								funcStatus = 0
							else
								if isDot then
									if wordBeginsDotted then
										lastWord = nil
									else
										wordBeginsDotted = true
									end
								else
									wordBeginsDotted = false
									lastWord = nil
								end

								funcStatus = ((isDot or char == ":") and funcStatus == 1 and 2) or 0
							end
						end
					elseif find(char,"%d") then
						local _,endPos = find(lineText,"%x+",col)
						local endPart = sub(lineText,endPos,endPos+1)
						if (endPart == "e+" or endPart == "e-") and find(sub(lineText,endPos+2,endPos+2),"%d") then
							endPos = endPos + 1
						end
						currentType = 6
						lastEnding = endPos
						highlights[col] = 6
						wordBeginsDotted = false
						lastWord = nil
						funcStatus = 0
					else
						highlights[col] = currentType
						local _,endPos = find(lineText,"%s+",col)
						if endPos then
							lastEnding = endPos
						end
					end
				end
			end

			self.ColoredLines[line] = highlights
			return highlights
		end

		funcs.Refresh = function(self)
			local start = tick()

			local linesFrame = self.Frame.Lines
			local hSize = math.max(0,linesFrame.AbsoluteSize.X)
			local vSize = math.max(0,linesFrame.AbsoluteSize.Y)
			local maxLines = math.ceil(vSize / self.FontSize)
			local maxCols = math.ceil(hSize / math.ceil(self.FontSize/2))
			local gsub = string.gsub
			local sub = string.sub

			local viewX,viewY = self.ViewX,self.ViewY

			local lineNumberStr = ""

			for row = 1,maxLines do
				local lineFrame = self.LineFrames[row]
				if not lineFrame then
					lineFrame = Instance.new("Frame")
					lineFrame.Name = "Line"
					lineFrame.Position = UDim2.new(0,0,0,(row-1)*self.FontSize)
					lineFrame.Size = UDim2.new(1,0,0,self.FontSize)
					lineFrame.BorderSizePixel = 0
					lineFrame.BackgroundTransparency = 1

					local selectionHighlight = Instance.new("Frame")
					selectionHighlight.Name = "SelectionHighlight"
					selectionHighlight.BorderSizePixel = 0
					selectionHighlight.BackgroundColor3 = Settings.Theme.Syntax.SelectionBack
					selectionHighlight.Parent = lineFrame

					local label = Instance.new("TextLabel")
					label.Name = "Label"
					label.BackgroundTransparency = 1
					label.Font = Enum.Font.Code
					label.TextSize = self.FontSize
					label.Size = UDim2.new(1,0,0,self.FontSize)
					label.RichText = true
					label.TextXAlignment = Enum.TextXAlignment.Left
					label.TextColor3 = self.Colors.Text
					label.ZIndex = 2
					label.Parent = lineFrame

					lineFrame.Parent = linesFrame
					self.LineFrames[row] = lineFrame
				end

				local relaY = viewY + row
				local lineText = self.Lines[relaY] or ""
				local resText = ""
				local highlights = self:HighlightLine(relaY)
				local colStart = viewX + 1

				local richTemplates = self.RichTemplates
				local textTemplate = richTemplates.Text
				local selectionTemplate = richTemplates.Selection
				local curType = highlights[colStart]
				local curTemplate = richTemplates[typeMap[curType]] or textTemplate

				-- Selection Highlight
				local selectionRange = self.SelectionRange
				local selPos1 = selectionRange[1]
				local selPos2 = selectionRange[2]
				local selRow,selColumn = selPos1[2],selPos1[1]
				local sel2Row,sel2Column = selPos2[2],selPos2[1]
				local selRelaX,selRelaY = viewX,relaY-1

				if selRelaY >= selPos1[2] and selRelaY <= selPos2[2] then
					local fontSizeX = math.ceil(self.FontSize/2)
					local posX = (selRelaY == selPos1[2] and selPos1[1] or 0) - viewX
					local sizeX = (selRelaY == selPos2[2] and selPos2[1]-posX-viewX or maxCols+viewX)

					lineFrame.SelectionHighlight.Position = UDim2.new(0,posX*fontSizeX,0,0)
					lineFrame.SelectionHighlight.Size = UDim2.new(0,sizeX*fontSizeX,1,0)
					lineFrame.SelectionHighlight.Visible = true
				else
					lineFrame.SelectionHighlight.Visible = false
				end

				-- Selection Text Color for first char
				local inSelection = selRelaY >= selRow and selRelaY <= sel2Row and (selRelaY == selRow and viewX >= selColumn or selRelaY ~= selRow) and (selRelaY == sel2Row and viewX < sel2Column or selRelaY ~= sel2Row)
				if inSelection then
					curType = -999
					curTemplate = selectionTemplate
				end

				for col = 2,maxCols do
					local relaX = viewX + col
					local selRelaX = relaX-1
					local posType = highlights[relaX]

					-- Selection Text Color
					local inSelection = selRelaY >= selRow and selRelaY <= sel2Row and (selRelaY == selRow and selRelaX >= selColumn or selRelaY ~= selRow) and (selRelaY == sel2Row and selRelaX < sel2Column or selRelaY ~= sel2Row)
					if inSelection then
						posType = -999
					end

					if posType ~= curType then
						local template = (inSelection and selectionTemplate) or richTemplates[typeMap[posType]] or textTemplate

						if template ~= curTemplate then
							local nextText = gsub(sub(lineText,colStart,relaX-1),"['\"<>&]",richReplace)
							resText = resText .. (curTemplate ~= textTemplate and (curTemplate .. nextText .. "</font>") or nextText)
							colStart = relaX
							curTemplate = template
						end
						curType = posType
					end
				end

				local lastText = gsub(sub(lineText,colStart,viewX+maxCols),"['\"<>&]",richReplace)
				--warn("SUB",colStart,viewX+maxCols-1)
				if #lastText > 0 then
					resText = resText .. (curTemplate ~= textTemplate and (curTemplate .. lastText .. "</font>") or lastText)
				end

				if self.Lines[relaY] then

					-- REMOVED LINE HIGHLIGHT DUE TO BUG OFFSET
					lineNumberStr = lineNumberStr .. (relaY == self.CursorY and ("<b>"..relaY.."</b>\n") or relaY .. "\n")
					--lineNumberStr = lineNumberStr .. (relaY == self.CursorY and (relaY.."\n") or relaY .. "\n")
				end

				lineFrame.Label.Text = resText
			end

			for i = maxLines+1,#self.LineFrames do
				self.LineFrames[i]:Destroy()
				self.LineFrames[i] = nil
			end

			self.Frame.LineNumbers.Text = lineNumberStr
			self:UpdateCursor()

			--print("REFRESH TIME",tick()-start)
		end

		funcs.UpdateView = function(self)
			local totalLinesStr = tostring(#self.Lines)
			local fontWidth = math.ceil(self.FontSize / 2)
			local linesOffset = #totalLinesStr*fontWidth + 4*fontWidth

			local linesFrame = self.Frame.Lines
			local hSize = linesFrame.AbsoluteSize.X
			local vSize = linesFrame.AbsoluteSize.Y
			local maxLines = math.ceil(vSize / self.FontSize)
			local totalWidth = self.MaxTextCols*fontWidth
			local scrollV = self.ScrollV
			local scrollH = self.ScrollH

			scrollV.VisibleSpace = maxLines
			scrollV.TotalSpace = #self.Lines + 1
			scrollH.VisibleSpace = math.ceil(hSize/fontWidth)
			scrollH.TotalSpace = self.MaxTextCols + 1

			scrollV.Gui.Visible = #self.Lines + 1 > maxLines
			scrollH.Gui.Visible = totalWidth > hSize

			local oldOffsets = self.FrameOffsets
			self.FrameOffsets = Vector2.new(scrollV.Gui.Visible and -16 or 0, scrollH.Gui.Visible and -16 or 0)
			if oldOffsets ~= self.FrameOffsets then
				self:UpdateView()
			else
				scrollV:ScrollTo(self.ViewY,true)
				scrollH:ScrollTo(self.ViewX,true)

				if scrollV.Gui.Visible and scrollH.Gui.Visible then
					scrollV.Gui.Size = UDim2.new(0,16,1,-16)
					scrollH.Gui.Size = UDim2.new(1,-16,0,16)
					self.GuiElems.ScrollCorner.Visible = true
				else
					scrollV.Gui.Size = UDim2.new(0,16,1,0)
					scrollH.Gui.Size = UDim2.new(1,0,0,16)
					self.GuiElems.ScrollCorner.Visible = false
				end

				self.ViewY = scrollV.Index
				self.ViewX = scrollH.Index
				self.Frame.Lines.Position = UDim2.new(0,linesOffset,0,0)
				self.Frame.Lines.Size = UDim2.new(1,-linesOffset+oldOffsets.X,1,oldOffsets.Y)
				self.Frame.LineNumbers.Position = UDim2.new(0,fontWidth,0,0)
				self.Frame.LineNumbers.Size = UDim2.new(0,#totalLinesStr*fontWidth,1,oldOffsets.Y)
				self.Frame.LineNumbers.TextSize = self.FontSize
			end
		end

		funcs.ProcessTextChange = function(self)
			local maxCols = 0
			local lines = self.Lines

			for i = 1,#lines do
				local lineLen = #lines[i]
				if lineLen > maxCols then
					maxCols = lineLen
				end
			end

			self.MaxTextCols = maxCols
			self:UpdateView()	
			self.Text = table.concat(self.Lines,"\n")
			self:MapNewLines()
			self:PreHighlight()
			self:Refresh()
			--self.TextChanged:Fire()
		end

		funcs.ConvertText = function(self,text,toEditor)
			if toEditor then
				--return text:gsub("\t",(" %s%s "):format(tabSub,tabSub))
				return text:gsub("\t","    ") -- Fixed unknown unicode showing when pressing TAB
			else
				return text:gsub((" %s%s "):format(tabSub,tabSub),"\t")
			end
		end

		funcs.GetText = function(self) -- TODO: better (use new tab format)
			local source = table.concat(self.Lines,"\n")
			return self:ConvertText(source,false) -- Tab Convert
		end

		funcs.SetText = function(self,txt)
			txt = self:ConvertText(txt,true) -- Tab Convert
			local lines = self.Lines
			table.clear(lines)
			local count = 1

			for line in txt:gmatch("([^\n\r]*)[\n\r]?") do
				local len = #line
				lines[count] = line
				count = count + 1
			end

			self:ProcessTextChange()
		end

		funcs.MakeRichTemplates = function(self)
			local floor = math.floor
			local templates = {}

			for name,color in pairs(self.Colors) do
				templates[name] = ('<font color="rgb(%s,%s,%s)">'):format(floor(color.r*255),floor(color.g*255),floor(color.b*255))
			end

			self.RichTemplates = templates
		end

		funcs.ApplyTheme = function(self)
			local colors = Settings.Theme.Syntax
			self.Colors = colors
			self.Frame.LineNumbers.TextColor3 = colors.Text
			self.Frame.BackgroundColor3 = colors.Background
		end

		local mt = {__index = funcs}

		local function new()
			if not builtInInited then initBuiltIn() end

			local scrollV = Lib.ScrollBar.new()
			local scrollH = Lib.ScrollBar.new(true)
			scrollH.Gui.Position = UDim2.new(0,0,1,-16)
			local obj = setmetatable({
				FontSize = 16,
				ViewX = 0,
				ViewY = 0,
				Colors = Settings.Theme.Syntax,
				ColoredLines = {},
				Lines = {""},
				LineFrames = {},
				Editable = true,
				Editing = false,
				CursorX = 0,
				CursorY = 0,
				FloatCursorX = 0,
				Text = "",
				PreHighlights = {},
				SelectionRange = {{-1,-1},{-1,-1}},
				NewLines = {},
				FrameOffsets = Vector2.new(0,0),
				MaxTextCols = 0,
				ScrollV = scrollV,
				ScrollH = scrollH
			},mt)

			scrollV.WheelIncrement = 3
			scrollH.Increment = 2
			scrollH.WheelIncrement = 7

			scrollV.Scrolled:Connect(function()
				obj.ViewY = scrollV.Index
				obj:Refresh()
			end)

			scrollH.Scrolled:Connect(function()
				obj.ViewX = scrollH.Index
				obj:Refresh()
			end)

			makeFrame(obj)
			obj:MakeRichTemplates()
			obj:ApplyTheme()
			scrollV:SetScrollFrame(obj.Frame.Lines)
			scrollV.Gui.Parent = obj.Frame
			scrollH.Gui.Parent = obj.Frame

			obj:UpdateView()
			obj.Frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				obj:UpdateView()
				obj:Refresh()
			end)

			return obj
		end

		return {new = new}
	end)()

	Lib.Checkbox = (function()
		local funcs = {}
		local c3 = Color3.fromRGB
		local v2 = Vector2.new
		local ud2s = UDim2.fromScale
		local ud2o = UDim2.fromOffset
		local ud = UDim.new
		local max = math.max
		local new = Instance.new
		local TweenSize = new("Frame").TweenSize
		local ti = TweenInfo.new
		local delay = delay

		local function ripple(object, color)
			local circle = new('Frame')
			circle.BackgroundColor3 = color
			circle.BackgroundTransparency = 0.75
			circle.BorderSizePixel = 0
			circle.AnchorPoint = v2(0.5, 0.5)
			circle.Size = ud2o()
			circle.Position = ud2s(0.5, 0.5)
			circle.Parent = object
			local rounding = new('UICorner')
			rounding.CornerRadius = ud(1)
			rounding.Parent = circle

			local abssz = object.AbsoluteSize
			local size = max(abssz.X, abssz.Y) * 5/3

			TweenSize(circle, ud2o(size, size), "Out", "Quart", 0.4)
			service.TweenService:Create(circle, ti(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {BackgroundTransparency = 1}):Play()

			service.Debris:AddItem(circle, 0.4)
		end

		local function initGui(self,frame)
			local checkbox = frame or create({
				{1,"ImageButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="Checkbox",Position=UDim2.new(0,3,0,3),Size=UDim2.new(0,16,0,16),}},
				{2,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="ripples",Parent={1},Size=UDim2.new(1,0,1,0),}},
				{3,"Frame",{BackgroundColor3=Color3.new(0.10196078568697,0.10196078568697,0.10196078568697),BorderSizePixel=0,Name="outline",Parent={1},Size=UDim2.new(0,16,0,16),}},
				{4,"Frame",{BackgroundColor3=Color3.new(0.14117647707462,0.14117647707462,0.14117647707462),BorderSizePixel=0,Name="filler",Parent={3},Position=UDim2.new(0,1,0,1),Size=UDim2.new(0,14,0,14),}},
				{5,"Frame",{BackgroundColor3=Color3.new(0.90196084976196,0.90196084976196,0.90196084976196),BorderSizePixel=0,Name="top",Parent={4},Size=UDim2.new(0,16,0,0),}},
				{6,"Frame",{AnchorPoint=Vector2.new(0,1),BackgroundColor3=Color3.new(0.90196084976196,0.90196084976196,0.90196084976196),BorderSizePixel=0,Name="bottom",Parent={4},Position=UDim2.new(0,0,0,14),Size=UDim2.new(0,16,0,0),}},
				{7,"Frame",{BackgroundColor3=Color3.new(0.90196084976196,0.90196084976196,0.90196084976196),BorderSizePixel=0,Name="left",Parent={4},Size=UDim2.new(0,0,0,16),}},
				{8,"Frame",{AnchorPoint=Vector2.new(1,0),BackgroundColor3=Color3.new(0.90196084976196,0.90196084976196,0.90196084976196),BorderSizePixel=0,Name="right",Parent={4},Position=UDim2.new(0,14,0,0),Size=UDim2.new(0,0,0,16),}},
				{9,"Frame",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,ClipsDescendants=true,Name="checkmark",Parent={4},Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0,0,0,20),}},
				{10,"ImageLabel",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Image="rbxassetid://6234266378",Parent={9},Position=UDim2.new(0.5,0,0.5,0),ScaleType=3,Size=UDim2.new(0,15,0,11),}},
				{11,"ImageLabel",{AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://6401617475",ImageColor3=Color3.new(0.20784313976765,0.69803923368454,0.98431372642517),Name="checkmark2",Parent={4},Position=UDim2.new(0.5,0,0.5,0),Size=UDim2.new(0,12,0,12),Visible=false,}},
				{12,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://6425281788",ImageTransparency=0.20000000298023,Name="middle",Parent={4},ScaleType=2,Size=UDim2.new(1,0,1,0),TileSize=UDim2.new(0,2,0,2),Visible=false,}},
				{13,"UICorner",{CornerRadius=UDim.new(0,2),Parent={3},}},
			})
			local outline = checkbox.outline
			local filler = outline.filler
			local checkmark = filler.checkmark
			local ripples_container = checkbox.ripples

			-- walls
			local top, bottom, left, right = filler.top, filler.bottom, filler.left, filler.right

			self.Gui = checkbox
			self.GuiElems = {
				Top = top,
				Bottom = bottom,
				Left = left,
				Right = right,
				Outline = outline,
				Filler = filler,
				Checkmark = checkmark,
				Checkmark2 = filler.checkmark2,
				Middle = filler.middle
			}
	
			-- New:
			--[[checkbox.Activated:Connect(function()
				if Lib.CheckMouseInGui(checkbox) then
					if self.Style == 0 then
						ripple(ripples_container, self.Disabled and self.Colors.Disabled or self.Colors.Primary)
					end

					if not self.Disabled then
						self:SetState(not self.Toggled,true)
					else
						self:Paint()
					end

					self.OnInput:Fire()
				end
			end)]]
			
			-- Best input compatibility:
			checkbox.MouseButton1Up:Connect(function()
				if Lib.CheckMouseInGui(checkbox) then
					if self.Style == 0 then
						ripple(ripples_container, self.Disabled and self.Colors.Disabled or self.Colors.Primary)
					end

					if not self.Disabled then
						self:SetState(not self.Toggled,true)
					else
						self:Paint()
					end

					self.OnInput:Fire()
				end
			end)

			-- Old:
			--[[checkbox.InputBegan:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 then
					local release
					release = service.UserInputService.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 then
							release:Disconnect()

							if Lib.CheckMouseInGui(checkbox) then
								if self.Style == 0 then
									ripple(ripples_container, self.Disabled and self.Colors.Disabled or self.Colors.Primary)
								end

								if not self.Disabled then
									self:SetState(not self.Toggled,true)
								else
									self:Paint()
								end
								
								self.OnInput:Fire()
							end
						end
					end)
				end
			end)]]

			self:Paint()
		end

		funcs.Collapse = function(self,anim)
			local guiElems = self.GuiElems
			if anim then
				TweenSize(guiElems.Top, ud2o(14, 14), "In", "Quart", 4/15, true)
				TweenSize(guiElems.Bottom, ud2o(14, 14), "In", "Quart", 4/15, true)
				TweenSize(guiElems.Left, ud2o(14, 14), "In", "Quart", 4/15, true)
				TweenSize(guiElems.Right, ud2o(14, 14), "In", "Quart", 4/15, true)
			else
				guiElems.Top.Size = ud2o(14, 14)
				guiElems.Bottom.Size = ud2o(14, 14)
				guiElems.Left.Size = ud2o(14, 14)
				guiElems.Right.Size = ud2o(14, 14)
			end
		end

		funcs.Expand = function(self,anim)
			local guiElems = self.GuiElems
			if anim then
				TweenSize(guiElems.Top, ud2o(14, 0), "InOut", "Quart", 4/15, true)
				TweenSize(guiElems.Bottom, ud2o(14, 0), "InOut", "Quart", 4/15, true)
				TweenSize(guiElems.Left, ud2o(0, 14), "InOut", "Quart", 4/15, true)
				TweenSize(guiElems.Right, ud2o(0, 14), "InOut", "Quart", 4/15, true)
			else
				guiElems.Top.Size = ud2o(14, 0)
				guiElems.Bottom.Size = ud2o(14, 0)
				guiElems.Left.Size = ud2o(0, 14)
				guiElems.Right.Size = ud2o(0, 14)
			end
		end

		funcs.Paint = function(self)
			local guiElems = self.GuiElems

			if self.Style == 0 then
				local color_base = self.Disabled and self.Colors.Disabled
				guiElems.Outline.BackgroundColor3 = color_base or (self.Toggled and self.Colors.Primary) or self.Colors.Secondary
				local walls_color = color_base or self.Colors.Primary
				guiElems.Top.BackgroundColor3 = walls_color
				guiElems.Bottom.BackgroundColor3 = walls_color
				guiElems.Left.BackgroundColor3 = walls_color
				guiElems.Right.BackgroundColor3 = walls_color
			else
				guiElems.Outline.BackgroundColor3 = self.Disabled and self.Colors.Disabled or self.Colors.Secondary
				guiElems.Filler.BackgroundColor3 = self.Disabled and self.Colors.DisabledBackground or self.Colors.Background
				guiElems.Checkmark2.ImageColor3 = self.Disabled and self.Colors.DisabledCheck or self.Colors.Primary
			end
		end

		funcs.SetState = function(self,val,anim)
			self.Toggled = val

			if self.OutlineColorTween then self.OutlineColorTween:Cancel() end
			local setStateTime = tick()
			self.LastSetStateTime = setStateTime

			if self.Toggled then
				if self.Style == 0 then
					if anim then
						self.OutlineColorTween = service.TweenService:Create(self.GuiElems.Outline, ti(4/15, Enum.EasingStyle.Circular, Enum.EasingDirection.Out), {BackgroundColor3 = self.Colors.Primary})
						self.OutlineColorTween:Play()
						delay(0.15, function()
							if setStateTime ~= self.LastSetStateTime then return end
							self:Paint()
							TweenSize(self.GuiElems.Checkmark, ud2o(14, 20), "Out", "Bounce", 2/15, true)
						end)
					else
						self.GuiElems.Outline.BackgroundColor3 = self.Colors.Primary
						self:Paint()
						self.GuiElems.Checkmark.Size = ud2o(14, 20)
					end
					self:Collapse(anim)
				else
					self:Paint()
					self.GuiElems.Checkmark2.Visible = true
					self.GuiElems.Middle.Visible = false
				end
			else
				if self.Style == 0 then
					if anim then
						self.OutlineColorTween = service.TweenService:Create(self.GuiElems.Outline, ti(4/15, Enum.EasingStyle.Circular, Enum.EasingDirection.In), {BackgroundColor3 = self.Colors.Secondary})
						self.OutlineColorTween:Play()
						delay(0.15, function()
							if setStateTime ~= self.LastSetStateTime then return end
							self:Paint()
							TweenSize(self.GuiElems.Checkmark, ud2o(0, 20), "Out", "Quad", 1/15, true)
						end)
					else
						self.GuiElems.Outline.BackgroundColor3 = self.Colors.Secondary
						self:Paint()
						self.GuiElems.Checkmark.Size = ud2o(0, 20)
					end
					self:Expand(anim)
				else
					self:Paint()
					self.GuiElems.Checkmark2.Visible = false
					self.GuiElems.Middle.Visible = self.Toggled == nil
				end
			end
		end

		local mt = {__index = funcs}

		local function new(style)
			local obj = setmetatable({
				Toggled = false,
				Disabled = false,
				OnInput = Lib.Signal.new(),
				Style = style or 0,
				Colors = {
					Background = c3(36,36,36),
					Primary = c3(49,176,230),
					Secondary = c3(25,25,25),
					Disabled = c3(64,64,64),
					DisabledBackground = c3(52,52,52),
					DisabledCheck = c3(80,80,80)
				}
			},mt)
			initGui(obj)
			return obj
		end

		local function fromFrame(frame)
			local obj = setmetatable({
				Toggled = false,
				Disabled = false,
				Colors = {
					Background = c3(36,36,36),
					Primary = c3(49,176,230),
					Secondary = c3(25,25,25),
					Disabled = c3(64,64,64),
					DisabledBackground = c3(52,52,52)
				}
			},mt)
			initGui(obj,frame)
			return obj
		end

		return {new = new, fromFrame}
	end)()

	Lib.BrickColorPicker = (function()
		local funcs = {}
		local paletteCount = 0
		local mouse = service.Players.LocalPlayer:GetMouse()
		local hexStartX = 4
		local hexSizeX = 27
		local hexTriangleStart = 1
		local hexTriangleSize = 8

		local bottomColors = {
			Color3.fromRGB(17,17,17),
			Color3.fromRGB(99,95,98),
			Color3.fromRGB(163,162,165),
			Color3.fromRGB(205,205,205),
			Color3.fromRGB(223,223,222),
			Color3.fromRGB(237,234,234),
			Color3.fromRGB(27,42,53),
			Color3.fromRGB(91,93,105),
			Color3.fromRGB(159,161,172),
			Color3.fromRGB(202,203,209),
			Color3.fromRGB(231,231,236),
			Color3.fromRGB(248,248,248)
		}

		local function isMouseInHexagon(hex, touchPos)
			local relativeX = touchPos.X - hex.AbsolutePosition.X
			local relativeY = touchPos.Y - hex.AbsolutePosition.Y
			if relativeX >= hexStartX and relativeX < hexStartX + hexSizeX then
				relativeX = relativeX - 4
				local relativeWidth = (13 - math.min(relativeX, 26 - relativeX)) / 13
				if relativeY >= hexTriangleStart + hexTriangleSize * relativeWidth and relativeY < hex.AbsoluteSize.Y - hexTriangleStart - hexTriangleSize * relativeWidth then
					return true
				end
			end
			return false
		end

		local function hexInput(self, hex, color)
			hex.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					if isMouseInHexagon(hex, input.Position) then
						self.OnSelect:Fire(color)
						self:Close()
					end
				end
			end)

			hex.InputChanged:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
					if isMouseInHexagon(hex, input.Position) then
						self.OnPreview:Fire(color)
					end
				end
			end)
		end

		local function createGui(self)
			local gui = create({
				{1,"ScreenGui",{Name="BrickColor",}},
				{2,"Frame",{Active=true,BackgroundColor3=Color3.new(0.17647059261799,0.17647059261799,0.17647059261799),BorderColor3=Color3.new(0.1294117718935,0.1294117718935,0.1294117718935),Parent={1},Position=UDim2.new(0.40000000596046,0,0.40000000596046,0),Size=UDim2.new(0,337,0,380),}},
				{3,"TextButton",{BackgroundColor3=Color3.new(0.2352941185236,0.2352941185236,0.2352941185236),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),BorderSizePixel=0,Font=3,Name="MoreColors",Parent={2},Position=UDim2.new(0,5,1,-30),Size=UDim2.new(1,-10,0,25),Text="More Colors",TextColor3=Color3.new(1,1,1),TextSize=14,}},
				{4,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Image="rbxassetid://1281023007",ImageColor3=Color3.new(0.33333334326744,0.33333334326744,0.49803924560547),Name="Hex",Parent={2},Size=UDim2.new(0,35,0,35),Visible=false,}},
			})
			local colorFrame = gui.Frame
			local hex = colorFrame.Hex

			for row = 1,13 do
				local columns = math.min(row,14-row)+6
				for column = 1,columns do
					local nextColor = BrickColor.palette(paletteCount).Color
					local newHex = hex:Clone()
					newHex.Position = UDim2.new(0, (column-1)*25-(columns-7)*13+3*26 + 1, 0, (row-1)*23 + 4)
					newHex.ImageColor3 = nextColor
					newHex.Visible = true
					hexInput(self,newHex,nextColor)
					newHex.Parent = colorFrame
					paletteCount = paletteCount + 1
				end
			end

			for column = 1,12 do
				local nextColor = bottomColors[column]
				local newHex = hex:Clone()
				newHex.Position = UDim2.new(0, (column-1)*25-(12-7)*13+3*26 + 3, 0, 308)
				newHex.ImageColor3 = nextColor
				newHex.Visible = true
				hexInput(self,newHex,nextColor)
				newHex.Parent = colorFrame
				paletteCount = paletteCount + 1
			end

			colorFrame.MoreColors.MouseButton1Click:Connect(function()
				self.OnMoreColors:Fire()
				self:Close()
			end)

			self.Gui = gui
		end

		funcs.SetMoreColorsVisible = function(self,vis)
			local colorFrame = self.Gui.Frame
			colorFrame.Size = UDim2.new(0,337,0,380 - (not vis and 33 or 0))
			colorFrame.MoreColors.Visible = vis
		end

		funcs.Show = function(self,x,y,prevColor)
			self.PrevColor = prevColor or self.PrevColor

			local reverseY = false

			local x,y = x or mouse.X, y or mouse.Y
			local maxX,maxY = mouse.ViewSizeX,mouse.ViewSizeY
			Lib.ShowGui(self.Gui)
			local sizeX,sizeY = self.Gui.Frame.AbsoluteSize.X,self.Gui.Frame.AbsoluteSize.Y

			if x + sizeX > maxX then x = self.ReverseX and x - sizeX or maxX - sizeX end
			if y + sizeY > maxY then reverseY = true end

			local closable = false
			if self.CloseEvent then self.CloseEvent:Disconnect() end

			self.CloseEvent = service.UserInputService.InputBegan:Connect(function(input)
				if not closable or (input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch) then
					return
				end

				if not Lib.CheckMouseInGui(self.Gui.Frame) then
					self.CloseEvent:Disconnect()
					self:Close()
				end
			end)


			if reverseY then
				local newY = y - sizeY - (self.ReverseYOffset or 0)
				y = newY >= 0 and newY or 0
			end

			self.Gui.Frame.Position = UDim2.new(0,x,0,y)

			Lib.FastWait()
			closable = true
		end

		funcs.Close = function(self)
			self.Gui.Parent = nil
			self.OnCancel:Fire()
		end

		local mt = {__index = funcs}

		local function new()
			local obj = setmetatable({
				OnPreview = Lib.Signal.new(),
				OnSelect = Lib.Signal.new(),
				OnCancel = Lib.Signal.new(),
				OnMoreColors = Lib.Signal.new(),
				PrevColor = Color3.new(0,0,0)
			}, mt)
			createGui(obj)
			return obj
		end

		return {new = new}
	end)()

	Lib.ColorPicker = (function() -- TODO: Convert to newer class model
		local funcs = {}

		local function new()
			local newMt = setmetatable({},{})

			newMt.OnSelect = Lib.Signal.new()
			newMt.OnCancel = Lib.Signal.new()
			newMt.OnPreview = Lib.Signal.new()

			local guiContents = create({
				{1,"Frame",{BackgroundColor3=Color3.new(0.17647059261799,0.17647059261799,0.17647059261799),BorderSizePixel=0,ClipsDescendants=true,Name="Content",Position=UDim2.new(0,0,0,20),Size=UDim2.new(1,0,1,-20),}},
				{2,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="BasicColors",Parent={1},Position=UDim2.new(0,5,0,5),Size=UDim2.new(0,180,0,200),}},
				{3,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={2},Position=UDim2.new(0,0,0,-5),Size=UDim2.new(1,0,0,26),Text="Basic Colors",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{4,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),Name="Blue",Parent={1},Position=UDim2.new(1,-63,0,255),Size=UDim2.new(0,52,0,16),}},
				{5,"TextBox",{BackgroundColor3=Color3.new(0.25098040699959,0.25098040699959,0.25098040699959),BackgroundTransparency=1,BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),Font=3,Name="Input",Parent={4},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,50,0,16),Text="0",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{6,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="ArrowFrame",Parent={5},Position=UDim2.new(1,-16,0,0),Size=UDim2.new(0,16,1,0),}},
				{7,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Up",Parent={6},Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{8,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={7},Size=UDim2.new(0,16,0,8),}},
				{9,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={8},Position=UDim2.new(0,8,0,3),Size=UDim2.new(0,1,0,1),}},
				{10,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={8},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{11,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={8},Position=UDim2.new(0,6,0,5),Size=UDim2.new(0,5,0,1),}},
				{12,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Down",Parent={6},Position=UDim2.new(0,0,0,8),Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{13,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={12},Size=UDim2.new(0,16,0,8),}},
				{14,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={13},Position=UDim2.new(0,8,0,5),Size=UDim2.new(0,1,0,1),}},
				{15,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={13},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{16,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={13},Position=UDim2.new(0,6,0,3),Size=UDim2.new(0,5,0,1),}},
				{17,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={4},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Blue:",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
				{18,"Frame",{BackgroundColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),BorderSizePixel=0,ClipsDescendants=true,Name="ColorSpaceFrame",Parent={1},Position=UDim2.new(1,-261,0,4),Size=UDim2.new(0,222,0,202),}},
				{19,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),BorderSizePixel=0,Image="rbxassetid://1072518406",Name="ColorSpace",Parent={18},Position=UDim2.new(0,1,0,1),Size=UDim2.new(0,220,0,200),}},
				{20,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="Scope",Parent={19},Position=UDim2.new(0,210,0,190),Size=UDim2.new(0,20,0,20),}},
				{21,"Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Name="Line",Parent={20},Position=UDim2.new(0,9,0,0),Size=UDim2.new(0,2,0,20),}},
				{22,"Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Name="Line",Parent={20},Position=UDim2.new(0,0,0,9),Size=UDim2.new(0,20,0,2),}},
				{23,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="CustomColors",Parent={1},Position=UDim2.new(0,5,0,210),Size=UDim2.new(0,180,0,90),}},
				{24,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={23},Size=UDim2.new(1,0,0,20),Text="Custom Colors (RC = Set)",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{25,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),Name="Green",Parent={1},Position=UDim2.new(1,-63,0,233),Size=UDim2.new(0,52,0,16),}},
				{26,"TextBox",{BackgroundColor3=Color3.new(0.25098040699959,0.25098040699959,0.25098040699959),BackgroundTransparency=1,BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),Font=3,Name="Input",Parent={25},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,50,0,16),Text="0",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{27,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="ArrowFrame",Parent={26},Position=UDim2.new(1,-16,0,0),Size=UDim2.new(0,16,1,0),}},
				{28,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Up",Parent={27},Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{29,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={28},Size=UDim2.new(0,16,0,8),}},
				{30,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={29},Position=UDim2.new(0,8,0,3),Size=UDim2.new(0,1,0,1),}},
				{31,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={29},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{32,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={29},Position=UDim2.new(0,6,0,5),Size=UDim2.new(0,5,0,1),}},
				{33,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Down",Parent={27},Position=UDim2.new(0,0,0,8),Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{34,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={33},Size=UDim2.new(0,16,0,8),}},
				{35,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={34},Position=UDim2.new(0,8,0,5),Size=UDim2.new(0,1,0,1),}},
				{36,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={34},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{37,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={34},Position=UDim2.new(0,6,0,3),Size=UDim2.new(0,5,0,1),}},
				{38,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={25},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Green:",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
				{39,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),Name="Hue",Parent={1},Position=UDim2.new(1,-180,0,211),Size=UDim2.new(0,52,0,16),}},
				{40,"TextBox",{BackgroundColor3=Color3.new(0.25098040699959,0.25098040699959,0.25098040699959),BackgroundTransparency=1,BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),Font=3,Name="Input",Parent={39},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,50,0,16),Text="0",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{41,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="ArrowFrame",Parent={40},Position=UDim2.new(1,-16,0,0),Size=UDim2.new(0,16,1,0),}},
				{42,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Up",Parent={41},Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{43,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={42},Size=UDim2.new(0,16,0,8),}},
				{44,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={43},Position=UDim2.new(0,8,0,3),Size=UDim2.new(0,1,0,1),}},
				{45,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={43},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{46,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={43},Position=UDim2.new(0,6,0,5),Size=UDim2.new(0,5,0,1),}},
				{47,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Down",Parent={41},Position=UDim2.new(0,0,0,8),Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{48,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={47},Size=UDim2.new(0,16,0,8),}},
				{49,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={48},Position=UDim2.new(0,8,0,5),Size=UDim2.new(0,1,0,1),}},
				{50,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={48},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{51,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={48},Position=UDim2.new(0,6,0,3),Size=UDim2.new(0,5,0,1),}},
				{52,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={39},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Hue:",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
				{53,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),Name="Preview",Parent={1},Position=UDim2.new(1,-260,0,211),Size=UDim2.new(0,35,1,-245),}},
				{54,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),Name="Red",Parent={1},Position=UDim2.new(1,-63,0,211),Size=UDim2.new(0,52,0,16),}},
				{55,"TextBox",{BackgroundColor3=Color3.new(0.25098040699959,0.25098040699959,0.25098040699959),BackgroundTransparency=1,BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),Font=3,Name="Input",Parent={54},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,50,0,16),Text="0",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{56,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="ArrowFrame",Parent={55},Position=UDim2.new(1,-16,0,0),Size=UDim2.new(0,16,1,0),}},
				{57,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Up",Parent={56},Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{58,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={57},Size=UDim2.new(0,16,0,8),}},
				{59,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={58},Position=UDim2.new(0,8,0,3),Size=UDim2.new(0,1,0,1),}},
				{60,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={58},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{61,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={58},Position=UDim2.new(0,6,0,5),Size=UDim2.new(0,5,0,1),}},
				{62,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Down",Parent={56},Position=UDim2.new(0,0,0,8),Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{63,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={62},Size=UDim2.new(0,16,0,8),}},
				{64,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={63},Position=UDim2.new(0,8,0,5),Size=UDim2.new(0,1,0,1),}},
				{65,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={63},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{66,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={63},Position=UDim2.new(0,6,0,3),Size=UDim2.new(0,5,0,1),}},
				{67,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={54},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Red:",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
				{68,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),Name="Sat",Parent={1},Position=UDim2.new(1,-180,0,233),Size=UDim2.new(0,52,0,16),}},
				{69,"TextBox",{BackgroundColor3=Color3.new(0.25098040699959,0.25098040699959,0.25098040699959),BackgroundTransparency=1,BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),Font=3,Name="Input",Parent={68},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,50,0,16),Text="0",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{70,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="ArrowFrame",Parent={69},Position=UDim2.new(1,-16,0,0),Size=UDim2.new(0,16,1,0),}},
				{71,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Up",Parent={70},Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{72,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={71},Size=UDim2.new(0,16,0,8),}},
				{73,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={72},Position=UDim2.new(0,8,0,3),Size=UDim2.new(0,1,0,1),}},
				{74,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={72},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{75,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={72},Position=UDim2.new(0,6,0,5),Size=UDim2.new(0,5,0,1),}},
				{76,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Down",Parent={70},Position=UDim2.new(0,0,0,8),Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{77,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={76},Size=UDim2.new(0,16,0,8),}},
				{78,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={77},Position=UDim2.new(0,8,0,5),Size=UDim2.new(0,1,0,1),}},
				{79,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={77},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{80,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={77},Position=UDim2.new(0,6,0,3),Size=UDim2.new(0,5,0,1),}},
				{81,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={68},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Sat:",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
				{82,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),Name="Val",Parent={1},Position=UDim2.new(1,-180,0,255),Size=UDim2.new(0,52,0,16),}},
				{83,"TextBox",{BackgroundColor3=Color3.new(0.25098040699959,0.25098040699959,0.25098040699959),BackgroundTransparency=1,BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),Font=3,Name="Input",Parent={82},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,50,0,16),Text="255",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{84,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="ArrowFrame",Parent={83},Position=UDim2.new(1,-16,0,0),Size=UDim2.new(0,16,1,0),}},
				{85,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Up",Parent={84},Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{86,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={85},Size=UDim2.new(0,16,0,8),}},
				{87,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={86},Position=UDim2.new(0,8,0,3),Size=UDim2.new(0,1,0,1),}},
				{88,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={86},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{89,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={86},Position=UDim2.new(0,6,0,5),Size=UDim2.new(0,5,0,1),}},
				{90,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="Down",Parent={84},Position=UDim2.new(0,0,0,8),Size=UDim2.new(1,0,0,8),Text="",TextSize=14,}},
				{91,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={90},Size=UDim2.new(0,16,0,8),}},
				{92,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={91},Position=UDim2.new(0,8,0,5),Size=UDim2.new(0,1,0,1),}},
				{93,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={91},Position=UDim2.new(0,7,0,4),Size=UDim2.new(0,3,0,1),}},
				{94,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={91},Position=UDim2.new(0,6,0,3),Size=UDim2.new(0,5,0,1),}},
				{95,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={82},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Val:",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
				{96,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2352941185236,0.2352941185236,0.2352941185236),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),Font=3,Name="Cancel",Parent={1},Position=UDim2.new(1,-105,1,-28),Size=UDim2.new(0,100,0,25),Text="Cancel",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,}},
				{97,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2352941185236,0.2352941185236,0.2352941185236),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),Font=3,Name="Ok",Parent={1},Position=UDim2.new(1,-210,1,-28),Size=UDim2.new(0,100,0,25),Text="OK",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,}},
				{98,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),Image="rbxassetid://1072518502",Name="ColorStrip",Parent={1},Position=UDim2.new(1,-30,0,5),Size=UDim2.new(0,13,0,200),}},
				{99,"Frame",{BackgroundColor3=Color3.new(0.3137255012989,0.3137255012989,0.3137255012989),BackgroundTransparency=1,BorderSizePixel=0,Name="ArrowFrame",Parent={1},Position=UDim2.new(1,-16,0,1),Size=UDim2.new(0,5,0,208),}},
				{100,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={99},Position=UDim2.new(0,-2,0,-4),Size=UDim2.new(0,8,0,16),}},
				{101,"Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Parent={100},Position=UDim2.new(0,2,0,8),Size=UDim2.new(0,1,0,1),}},
				{102,"Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Parent={100},Position=UDim2.new(0,3,0,7),Size=UDim2.new(0,1,0,3),}},
				{103,"Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Parent={100},Position=UDim2.new(0,4,0,6),Size=UDim2.new(0,1,0,5),}},
				{104,"Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Parent={100},Position=UDim2.new(0,5,0,5),Size=UDim2.new(0,1,0,7),}},
				{105,"Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Parent={100},Position=UDim2.new(0,6,0,4),Size=UDim2.new(0,1,0,9),}},
			})
			local window = Lib.Window.new()
			window.Resizable = false
			window.Alignable = false
			window:SetTitle("Color Picker")
			window:Resize(450,330)
			for i,v in pairs(guiContents:GetChildren()) do
				v.Parent = window.GuiElems.Content
			end
			newMt.Window = window
			newMt.Gui = window.Gui
			local pickerGui = window.Gui.Main
			local pickerTopBar = pickerGui.TopBar
			local pickerFrame = pickerGui.Content
			local colorSpace = pickerFrame.ColorSpaceFrame.ColorSpace
			local colorStrip = pickerFrame.ColorStrip
			local previewFrame = pickerFrame.Preview
			local basicColorsFrame = pickerFrame.BasicColors
			local customColorsFrame = pickerFrame.CustomColors
			local okButton = pickerFrame.Ok
			local cancelButton = pickerFrame.Cancel
			local closeButton = pickerTopBar.Close

			local colorScope = colorSpace.Scope
			local colorArrow = pickerFrame.ArrowFrame.Arrow

			local hueInput = pickerFrame.Hue.Input
			local satInput = pickerFrame.Sat.Input
			local valInput = pickerFrame.Val.Input

			local redInput = pickerFrame.Red.Input
			local greenInput = pickerFrame.Green.Input
			local blueInput = pickerFrame.Blue.Input

			local user = service.UserInputService
			local mouse = service.Players.LocalPlayer:GetMouse()

			local hue,sat,val = 0,0,1
			local red,green,blue = 1,1,1
			local chosenColor = Color3.new(0,0,0)

			local basicColors = {Color3.new(0,0,0),Color3.new(0.66666668653488,0,0),Color3.new(0,0.33333334326744,0),Color3.new(0.66666668653488,0.33333334326744,0),Color3.new(0,0.66666668653488,0),Color3.new(0.66666668653488,0.66666668653488,0),Color3.new(0,1,0),Color3.new(0.66666668653488,1,0),Color3.new(0,0,0.49803924560547),Color3.new(0.66666668653488,0,0.49803924560547),Color3.new(0,0.33333334326744,0.49803924560547),Color3.new(0.66666668653488,0.33333334326744,0.49803924560547),Color3.new(0,0.66666668653488,0.49803924560547),Color3.new(0.66666668653488,0.66666668653488,0.49803924560547),Color3.new(0,1,0.49803924560547),Color3.new(0.66666668653488,1,0.49803924560547),Color3.new(0,0,1),Color3.new(0.66666668653488,0,1),Color3.new(0,0.33333334326744,1),Color3.new(0.66666668653488,0.33333334326744,1),Color3.new(0,0.66666668653488,1),Color3.new(0.66666668653488,0.66666668653488,1),Color3.new(0,1,1),Color3.new(0.66666668653488,1,1),Color3.new(0.33333334326744,0,0),Color3.new(1,0,0),Color3.new(0.33333334326744,0.33333334326744,0),Color3.new(1,0.33333334326744,0),Color3.new(0.33333334326744,0.66666668653488,0),Color3.new(1,0.66666668653488,0),Color3.new(0.33333334326744,1,0),Color3.new(1,1,0),Color3.new(0.33333334326744,0,0.49803924560547),Color3.new(1,0,0.49803924560547),Color3.new(0.33333334326744,0.33333334326744,0.49803924560547),Color3.new(1,0.33333334326744,0.49803924560547),Color3.new(0.33333334326744,0.66666668653488,0.49803924560547),Color3.new(1,0.66666668653488,0.49803924560547),Color3.new(0.33333334326744,1,0.49803924560547),Color3.new(1,1,0.49803924560547),Color3.new(0.33333334326744,0,1),Color3.new(1,0,1),Color3.new(0.33333334326744,0.33333334326744,1),Color3.new(1,0.33333334326744,1),Color3.new(0.33333334326744,0.66666668653488,1),Color3.new(1,0.66666668653488,1),Color3.new(0.33333334326744,1,1),Color3.new(1,1,1)}
			local customColors = {}

			local function updateColor(noupdate)
				local relativeX, relativeY, relativeStripY = 219 - hue * 219, 199 - sat * 199, 199 - val * 199
				local hsvColor = Color3.fromHSV(hue, sat, val)

				if noupdate == 2 or not noupdate then
					hueInput.Text = tostring(math.ceil(359 * hue))
					satInput.Text = tostring(math.ceil(255 * sat))
					valInput.Text = tostring(math.floor(255 * val))
				end
				if noupdate == 1 or not noupdate then
					redInput.Text = tostring(math.floor(255 * red))
					greenInput.Text = tostring(math.floor(255 * green))
					blueInput.Text = tostring(math.floor(255 * blue))
				end

				chosenColor = Color3.new(red, green, blue)
				colorScope.Position = UDim2.new(0, (relativeX - 9), 0, (relativeY - 9))
				colorStrip.ImageColor3 = Color3.fromHSV(hue, sat, 1)
				colorArrow.Position = UDim2.new(0, -2, 0, (relativeStripY - 4))
				previewFrame.BackgroundColor3 = chosenColor

				newMt.Color = chosenColor
				newMt.OnPreview:Fire(chosenColor)
			end

			local function handleInputBegan(input, updateFunc)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					while user:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
						updateFunc()task.wait()
					end
				end
			end

			local function colorSpaceInput()
				local relativeX = mouse.X - colorSpace.AbsolutePosition.X
				local relativeY = mouse.Y - colorSpace.AbsolutePosition.Y

				if relativeX < 0 then relativeX = 0 elseif relativeX > 219 then relativeX = 219 end
				if relativeY < 0 then relativeY = 0 elseif relativeY > 199 then relativeY = 199 end

				hue = (219 - relativeX) / 219
				sat = (199 - relativeY) / 199

				local hsvColor = Color3.fromHSV(hue, sat, val)
				red, green, blue = hsvColor.R, hsvColor.G, hsvColor.B
				updateColor()
			end

			local function colorStripInput()
				local relativeY = mouse.Y - colorStrip.AbsolutePosition.Y

				if relativeY < 0 then relativeY = 0 elseif relativeY > 199 then relativeY = 199 end	

				val = (199 - relativeY) / 199

				local hsvColor = Color3.fromHSV(hue, sat, val)
				red, green, blue = hsvColor.R, hsvColor.G, hsvColor.B
				updateColor()
			end

			colorSpace.InputBegan:Connect(function(input) handleInputBegan(input, colorSpaceInput) end)
			colorStrip.InputBegan:Connect(function(input) handleInputBegan(input, colorStripInput) end)

			local function hookButtons(frame, func)
				frame.ArrowFrame.Up.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						local releaseEvent, runEvent
						local startTime = tick()
						local pressing = true
						local startNum = tonumber(frame.Text)

						if not startNum then return end

						releaseEvent = user.InputEnded:Connect(function(endInput)
							if endInput.UserInputType == Enum.UserInputType.MouseButton1 or endInput.UserInputType == Enum.UserInputType.Touch then
								releaseEvent:Disconnect()
								pressing = false
							end
						end)

						startNum = startNum + 1
						func(startNum)
						while pressing do
							if tick() - startTime > 0.3 then
								startNum = startNum + 1
								func(startNum)
								startTime = tick()
							end
							task.wait(0.1)
						end
					end
				end)

				frame.ArrowFrame.Down.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						local releaseEvent, runEvent
						local startTime = tick()
						local pressing = true
						local startNum = tonumber(frame.Text)

						if not startNum then return end

						releaseEvent = user.InputEnded:Connect(function(endInput)
							if endInput.UserInputType == Enum.UserInputType.MouseButton1 or endInput.UserInputType == Enum.UserInputType.Touch then
								releaseEvent:Disconnect()
								pressing = false
							end
						end)

						startNum = startNum - 1
						func(startNum)
						while pressing do
							if tick() - startTime > 0.3 then
								startNum = startNum - 1
								func(startNum)
								startTime = tick()
							end
							task.wait(0.1)
						end
					end
				end)
			end

			--[[local function UpdateBox(TextBox, Value, IsHSV, ...)
				local number = tonumber(TextBox.Text)
				if number then
					number = math.clamp(math.floor(number), 0, Value) / Value
					local HSV = Color3.fromHSV(func(number))
					red, green, blue = HSV.R, HSV.G, HSV.B
					
					TextBox.Text = tostring(number):sub(4)
					updateColor(IsHSV)
				end
			end]]

			local function updateHue(str)
				local num = tonumber(str)
				if num then
					hue = math.clamp(math.floor(num),0,359)/359
					local hsvColor = Color3.fromHSV(hue,sat,val)
					red,green,blue = hsvColor.r,hsvColor.g,hsvColor.b

					hueInput.Text = tostring(hue*359)
					updateColor(1)
				end
			end
			hueInput.FocusLost:Connect(function() updateHue(hueInput.Text) end) hookButtons(hueInput, hueInput)

			local function updateSat(str)
				local num = tonumber(str)
				if num then
					sat = math.clamp(math.floor(num),0,255)/255
					local hsvColor = Color3.fromHSV(hue,sat,val)
					red,green,blue = hsvColor.r,hsvColor.g,hsvColor.b
					satInput.Text = tostring(sat*255)
					updateColor(1)
				end
			end
			satInput.FocusLost:Connect(function() updateSat(satInput.Text) end) hookButtons(satInput,updateSat)

			local function updateVal(str)
				local num = tonumber(str)
				if num then
					val = math.clamp(math.floor(num),0,255)/255
					local hsvColor = Color3.fromHSV(hue,sat,val)
					red,green,blue = hsvColor.r,hsvColor.g,hsvColor.b
					valInput.Text = tostring(val*255)
					updateColor(1)
				end
			end
			valInput.FocusLost:Connect(function() updateVal(valInput.Text) end) hookButtons(valInput,updateVal)

			local function updateRed(str)
				local num = tonumber(str)
				if num then
					red = math.clamp(math.floor(num),0,255)/255
					local newColor = Color3.new(red,green,blue)
					hue,sat,val = Color3.toHSV(newColor)
					redInput.Text = tostring(red*255)
					updateColor(2)
				end
			end
			redInput.FocusLost:Connect(function() updateRed(redInput.Text) end) hookButtons(redInput,updateRed)

			local function updateGreen(str)
				local num = tonumber(str)
				if num then
					green = math.clamp(math.floor(num),0,255)/255
					local newColor = Color3.new(red,green,blue)
					hue,sat,val = Color3.toHSV(newColor)
					greenInput.Text = tostring(green*255)
					updateColor(2)
				end
			end
			greenInput.FocusLost:Connect(function() updateGreen(greenInput.Text) end) hookButtons(greenInput,updateGreen)

			local function updateBlue(str)
				local num = tonumber(str)
				if num then
					blue = math.clamp(math.floor(num),0,255)/255
					local newColor = Color3.new(red,green,blue)
					hue,sat,val = Color3.toHSV(newColor)
					blueInput.Text = tostring(blue*255)
					updateColor(2)
				end
			end
			blueInput.FocusLost:Connect(function() updateBlue(blueInput.Text) end) hookButtons(blueInput,updateBlue)

			local colorChoice = Instance.new("TextButton")
			colorChoice.Name = "Choice"
			colorChoice.Size = UDim2.new(0,25,0,18)
			colorChoice.BorderColor3 = Color3.fromRGB(55,55,55)
			colorChoice.Text = ""
			colorChoice.AutoButtonColor = false

			local row = 0
			local column = 0
			for i,v in pairs(basicColors) do
				local newColor = colorChoice:Clone()
				newColor.BackgroundColor3 = v
				newColor.Position = UDim2.new(0,1 + 30*column,0,21 + 23*row)

				newColor.MouseButton1Click:Connect(function()
					red,green,blue = v.r,v.g,v.b
					local newColor = Color3.new(red,green,blue)
					hue,sat,val = Color3.toHSV(newColor)
					updateColor()
				end)

				newColor.Parent = basicColorsFrame
				column = column + 1
				if column == 6 then row = row + 1 column = 0 end
			end

			row = 0
			column = 0
			for i = 1,12 do
				local color = customColors[i] or Color3.new(0,0,0)
				local newColor = colorChoice:Clone()
				newColor.BackgroundColor3 = color
				newColor.Position = UDim2.new(0,1 + 30*column,0,20 + 23*row)

				newColor.MouseButton1Click:Connect(function()
					local curColor = customColors[i] or Color3.new(0,0,0)
					red,green,blue = curColor.r,curColor.g,curColor.b
					hue,sat,val = Color3.toHSV(curColor)
					updateColor()
				end)

				newColor.MouseButton2Click:Connect(function()
					customColors[i] = chosenColor
					newColor.BackgroundColor3 = chosenColor
				end)

				newColor.Parent = customColorsFrame
				column = column + 1
				if column == 6 then row = row + 1 column = 0 end
			end

			okButton.MouseButton1Click:Connect(function() newMt.OnSelect:Fire(chosenColor) window:Close() end)
			okButton.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then okButton.BackgroundTransparency = 0.4 end end)
			okButton.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then okButton.BackgroundTransparency = 0 end end)


			cancelButton.MouseButton1Click:Connect(function() newMt.OnCancel:Fire() window:Close() end)
			cancelButton.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then cancelButton.BackgroundTransparency = 0.4 end end)
			cancelButton.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then cancelButton.BackgroundTransparency = 0 end end)

			updateColor()

			newMt.SetColor = function(self,color)
				red,green,blue = color.r,color.g,color.b
				hue,sat,val = Color3.toHSV(color)
				updateColor()
			end

			newMt.Show = function(self)
				self.Window:Show()
			end

			return newMt
		end

		return {new = new}
	end)()

	Lib.NumberSequenceEditor = (function()
		local function new() -- TODO: Convert to newer class model
			local newMt = setmetatable({},{})
			newMt.OnSelect = Lib.Signal.new()
			newMt.OnCancel = Lib.Signal.new()
			newMt.OnPreview = Lib.Signal.new()

			local guiContents = create({
				{1,"Frame",{BackgroundColor3=Color3.new(0.17647059261799,0.17647059261799,0.17647059261799),BorderSizePixel=0,ClipsDescendants=true,Name="Content",Position=UDim2.new(0,0,0,20),Size=UDim2.new(1,0,1,-20),}},
				{2,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),Name="Time",Parent={1},Position=UDim2.new(0,40,0,210),Size=UDim2.new(0,60,0,20),}},
				{3,"TextBox",{BackgroundColor3=Color3.new(0.25098040699959,0.25098040699959,0.25098040699959),BackgroundTransparency=1,BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),ClipsDescendants=true,Font=3,Name="Input",Parent={2},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,58,0,20),Text="0",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{4,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={2},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Time",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
				{5,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2352941185236,0.2352941185236,0.2352941185236),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),Font=3,Name="Close",Parent={1},Position=UDim2.new(1,-90,0,210),Size=UDim2.new(0,80,0,20),Text="Close",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,}},
				{6,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2352941185236,0.2352941185236,0.2352941185236),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),Font=3,Name="Reset",Parent={1},Position=UDim2.new(1,-180,0,210),Size=UDim2.new(0,80,0,20),Text="Reset",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,}},
				{7,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2352941185236,0.2352941185236,0.2352941185236),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),Font=3,Name="Delete",Parent={1},Position=UDim2.new(0,380,0,210),Size=UDim2.new(0,80,0,20),Text="Delete",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,}},
				{8,"Frame",{BackgroundColor3=Color3.new(0.17647059261799,0.17647059261799,0.17647059261799),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),Name="NumberLineOutlines",Parent={1},Position=UDim2.new(0,10,0,20),Size=UDim2.new(1,-20,0,170),}},
				{9,"Frame",{BackgroundColor3=Color3.new(0.25098040699959,0.25098040699959,0.25098040699959),BackgroundTransparency=1,BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),Name="NumberLine",Parent={1},Position=UDim2.new(0,10,0,20),Size=UDim2.new(1,-20,0,170),}},
				{10,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),Name="Value",Parent={1},Position=UDim2.new(0,170,0,210),Size=UDim2.new(0,60,0,20),}},
				{11,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={10},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Value",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
				{12,"TextBox",{BackgroundColor3=Color3.new(0.25098040699959,0.25098040699959,0.25098040699959),BackgroundTransparency=1,BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),ClipsDescendants=true,Font=3,Name="Input",Parent={10},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,58,0,20),Text="0",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{13,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),Name="Envelope",Parent={1},Position=UDim2.new(0,300,0,210),Size=UDim2.new(0,60,0,20),}},
				{14,"TextBox",{BackgroundColor3=Color3.new(0.25098040699959,0.25098040699959,0.25098040699959),BackgroundTransparency=1,BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),ClipsDescendants=true,Font=3,Name="Input",Parent={13},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,58,0,20),Text="0",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{15,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={13},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Envelope",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
			})
			local window = Lib.Window.new()
			window.Resizable = false
			window:Resize(680,265)
			window:SetTitle("NumberSequence Editor")
			newMt.Window = window
			newMt.Gui = window.Gui
			for i,v in pairs(guiContents:GetChildren()) do
				v.Parent = window.GuiElems.Content
			end
			local gui = window.Gui
			local pickerGui = gui.Main
			local pickerTopBar = pickerGui.TopBar
			local pickerFrame = pickerGui.Content
			local numberLine = pickerFrame.NumberLine
			local numberLineOutlines = pickerFrame.NumberLineOutlines
			local timeBox = pickerFrame.Time.Input
			local valueBox = pickerFrame.Value.Input
			local envelopeBox = pickerFrame.Envelope.Input
			local deleteButton = pickerFrame.Delete
			local resetButton = pickerFrame.Reset
			local closeButton = pickerFrame.Close
			local topClose = pickerTopBar.Close

			local points = {{1,0,3},{8,0.05,1},{5,0.6,2},{4,0.7,4},{6,1,4}}
			local lines = {}
			local eLines = {}
			local beginPoint = points[1]
			local endPoint = points[#points]
			local currentlySelected = nil
			local currentPoint = nil
			local resetSequence = nil

			local user = service.UserInputService
			local mouse = service.Players.LocalPlayer:GetMouse()

			for i = 2,10 do
				local newLine = Instance.new("Frame")
				newLine.BackgroundTransparency = 0.5
				newLine.BackgroundColor3 = Color3.new(96/255,96/255,96/255)
				newLine.BorderSizePixel = 0
				newLine.Size = UDim2.new(0,1,1,0)
				newLine.Position = UDim2.new((i-1)/(11-1),0,0,0)
				newLine.Parent = numberLineOutlines
			end

			for i = 2,4 do
				local newLine = Instance.new("Frame")
				newLine.BackgroundTransparency = 0.5
				newLine.BackgroundColor3 = Color3.new(96/255,96/255,96/255)
				newLine.BorderSizePixel = 0
				newLine.Size = UDim2.new(1,0,0,1)
				newLine.Position = UDim2.new(0,0,(i-1)/(5-1),0)
				newLine.Parent = numberLineOutlines
			end

			local lineTemp = Instance.new("Frame")
			lineTemp.BackgroundColor3 = Color3.new(0,0,0)
			lineTemp.BorderSizePixel = 0
			lineTemp.Size = UDim2.new(0,1,0,1)

			local sequenceLine = Instance.new("Frame")
			sequenceLine.BackgroundColor3 = Color3.new(0,0,0)
			sequenceLine.BorderSizePixel = 0
			sequenceLine.Size = UDim2.new(0,1,0,0)

			for i = 1,numberLine.AbsoluteSize.X do
				local line = sequenceLine:Clone()
				eLines[i] = line
				line.Name = "E"..tostring(i)
				line.BackgroundTransparency = 0.5
				line.BackgroundColor3 = Color3.new(199/255,44/255,28/255)
				line.Position = UDim2.new(0,i-1,0,0)
				line.Parent = numberLine
			end

			for i = 1,numberLine.AbsoluteSize.X do
				local line = sequenceLine:Clone()
				lines[i] = line
				line.Name = tostring(i)
				line.Position = UDim2.new(0,i-1,0,0)
				line.Parent = numberLine
			end

			local envelopeDrag = Instance.new("Frame")
			envelopeDrag.BackgroundTransparency = 1
			envelopeDrag.BackgroundColor3 = Color3.new(0,0,0)
			envelopeDrag.BorderSizePixel = 0
			envelopeDrag.Size = UDim2.new(0,7,0,20)
			envelopeDrag.Visible = false
			envelopeDrag.ZIndex = 2
			local envelopeDragLine = Instance.new("Frame",envelopeDrag)
			envelopeDragLine.Name = "Line"
			envelopeDragLine.BackgroundColor3 = Color3.new(0,0,0)
			envelopeDragLine.BorderSizePixel = 0
			envelopeDragLine.Position = UDim2.new(0,3,0,0)
			envelopeDragLine.Size = UDim2.new(0,1,0,20)
			envelopeDragLine.ZIndex = 2

			local envelopeDragTop,envelopeDragBottom = envelopeDrag:Clone(),envelopeDrag:Clone()
			envelopeDragTop.Parent = numberLine
			envelopeDragBottom.Parent = numberLine

			local function buildSequence()
				local newPoints = {}
				for i,v in pairs(points) do
					table.insert(newPoints,NumberSequenceKeypoint.new(v[2],v[1],v[3]))
				end
				newMt.Sequence = NumberSequence.new(newPoints)
				newMt.OnSelect:Fire(newMt.Sequence)
			end

			local function round(num,places)
				local multi = 10^places
				return math.floor(num*multi + 0.5)/multi
			end

			local function updateInputs(point)
				if point then
					currentPoint = point
					local rawT,rawV,rawE = point[2],point[1],point[3]
					timeBox.Text = round(rawT,(rawT < 0.01 and 5) or (rawT < 0.1 and 4) or 3)
					valueBox.Text = round(rawV,(rawV < 0.01 and 5) or (rawV < 0.1 and 4) or (rawV < 1 and 3) or 2)
					envelopeBox.Text = round(rawE,(rawE < 0.01 and 5) or (rawE < 0.1 and 4) or (rawV < 1 and 3) or 2)

					local envelopeDistance = numberLine.AbsoluteSize.Y*(point[3]/10)
					envelopeDragTop.Position = UDim2.new(0,point[4].Position.X.Offset-1,0,point[4].Position.Y.Offset-envelopeDistance-17)
					envelopeDragTop.Visible = true
					envelopeDragBottom.Position = UDim2.new(0,point[4].Position.X.Offset-1,0,point[4].Position.Y.Offset+envelopeDistance+2)
					envelopeDragBottom.Visible = true
				end
			end

			envelopeDragTop.InputBegan:Connect(function(input)
				if (input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch) or not currentPoint or Lib.CheckMouseInGui(currentPoint[4].Select) then return end

				local mouseEvent, releaseEvent
				local maxSize = numberLine.AbsoluteSize.Y
				local mouseDelta = math.abs(envelopeDragTop.AbsolutePosition.Y - mouse.Y)

				envelopeDragTop.Line.Position = UDim2.new(0, 2, 0, 0)
				envelopeDragTop.Line.Size = UDim2.new(0, 3, 0, 20)

				releaseEvent = user.InputEnded:Connect(function(input)
					if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
					mouseEvent:Disconnect()
					releaseEvent:Disconnect()
					envelopeDragTop.Line.Position = UDim2.new(0, 3, 0, 0)
					envelopeDragTop.Line.Size = UDim2.new(0, 1, 0, 20)
				end)

				mouseEvent = user.InputChanged:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
						local topDiff = (currentPoint[4].AbsolutePosition.Y + 2) - (mouse.Y - mouseDelta) - 19
						local newEnvelope = 10 * (math.max(topDiff, 0) / maxSize)
						local maxEnvelope = math.min(currentPoint[1], 10 - currentPoint[1])
						currentPoint[3] = math.min(newEnvelope, maxEnvelope)
						newMt:Redraw()
						buildSequence()
						updateInputs(currentPoint)
					end
				end)
			end)

			envelopeDragBottom.InputBegan:Connect(function(input)
				if (input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch) or not currentPoint or Lib.CheckMouseInGui(currentPoint[4].Select) then return end

				local mouseEvent, releaseEvent
				local maxSize = numberLine.AbsoluteSize.Y
				local mouseDelta = math.abs(envelopeDragBottom.AbsolutePosition.Y - mouse.Y)

				envelopeDragBottom.Line.Position = UDim2.new(0, 2, 0, 0)
				envelopeDragBottom.Line.Size = UDim2.new(0, 3, 0, 20)

				releaseEvent = user.InputEnded:Connect(function(input)
					if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
					mouseEvent:Disconnect()
					releaseEvent:Disconnect()
					envelopeDragBottom.Line.Position = UDim2.new(0, 3, 0, 0)
					envelopeDragBottom.Line.Size = UDim2.new(0, 1, 0, 20)
				end)

				mouseEvent = user.InputChanged:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
						local bottomDiff = (mouse.Y + (20 - mouseDelta)) - (currentPoint[4].AbsolutePosition.Y + 2) - 19
						local newEnvelope = 10 * (math.max(bottomDiff, 0) / maxSize)
						local maxEnvelope = math.min(currentPoint[1], 10 - currentPoint[1])
						currentPoint[3] = math.min(newEnvelope, maxEnvelope)
						newMt:Redraw()
						buildSequence()
						updateInputs(currentPoint)
					end
				end)
			end)

			local function placePoint(point)
				local newPoint = Instance.new("Frame")
				newPoint.Name = "Point"
				newPoint.BorderSizePixel = 0
				newPoint.Size = UDim2.new(0,5,0,5)
				newPoint.Position = UDim2.new(0,math.floor((numberLine.AbsoluteSize.X-1) * point[2])-2,0,numberLine.AbsoluteSize.Y*(10-point[1])/10-2)
				newPoint.BackgroundColor3 = Color3.new(0,0,0)

				local newSelect = Instance.new("Frame")
				newSelect.Name = "Select"
				newSelect.BackgroundTransparency = 1
				newSelect.BackgroundColor3 = Color3.new(199/255,44/255,28/255)
				newSelect.Position = UDim2.new(0,-2,0,-2)
				newSelect.Size = UDim2.new(0,9,0,9)
				newSelect.Parent = newPoint

				newPoint.Parent = numberLine


				newSelect.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
						for i, v in pairs(points) do 
							v[4].Select.BackgroundTransparency = 1 
						end

						newSelect.BackgroundTransparency = 0
						updateInputs(point)
					end

					if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and not currentlySelected then
						currentPoint = point
						local mouseEvent, releaseEvent
						currentlySelected = true
						newSelect.BackgroundColor3 = Color3.new(249/255, 191/255, 59/255)

						local oldEnvelope = point[3]

						releaseEvent = user.InputEnded:Connect(function(input)
							if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then	return end

							mouseEvent:Disconnect()
							releaseEvent:Disconnect()
							currentlySelected = nil
							newSelect.BackgroundColor3 = Color3.new(199/255, 44/255, 28/255)
						end)

						mouseEvent = user.InputChanged:Connect(function(input)
							if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
								local maxX = numberLine.AbsoluteSize.X - 1
								local relativeX = (input.Position.X - numberLine.AbsolutePosition.X)
								if relativeX < 0 then relativeX = 0 end
								if relativeX > maxX then relativeX = maxX end

								local maxY = numberLine.AbsoluteSize.Y - 1
								local relativeY = (input.Position.Y - numberLine.AbsolutePosition.Y)
								if relativeY < 0 then relativeY = 0 end
								if relativeY > maxY then relativeY = maxY end

								if point ~= beginPoint and point ~= endPoint then
									point[2] = relativeX / maxX
								end

								point[1] = 10 - (relativeY / maxY) * 10
								local maxEnvelope = math.min(point[1], 10 - point[1])
								point[3] = math.min(oldEnvelope, maxEnvelope)
								newMt:Redraw()
								updateInputs(point)

								for i, v in pairs(points) do 
									v[4].Select.BackgroundTransparency = 1 
								end

								newSelect.BackgroundTransparency = 0
								buildSequence()
							end
						end)
					end
				end)

				return newPoint
			end

			local function placePoints()
				for i,v in pairs(points) do
					v[4] = placePoint(v)
				end
			end

			local function redraw(self)
				local numberLineSize = numberLine.AbsoluteSize
				table.sort(points,function(a,b) return a[2] < b[2] end)
				for i,v in pairs(points) do
					v[4].Position = UDim2.new(0,math.floor((numberLineSize.X-1) * v[2])-2,0,(numberLineSize.Y-1)*(10-v[1])/10-2)
				end
				lines[1].Size = UDim2.new(0,1,0,0)
				for i = 1,#points-1 do
					local fromPoint = points[i]
					local toPoint = points[i+1]
					local deltaY = toPoint[4].Position.Y.Offset-fromPoint[4].Position.Y.Offset
					local deltaX = toPoint[4].Position.X.Offset-fromPoint[4].Position.X.Offset
					local slope = deltaY/deltaX

					local fromEnvelope = fromPoint[3]
					local nextEnvelope = toPoint[3]

					local currentRise = math.abs(slope)
					local totalRise = 0
					local maxRise = math.abs(toPoint[4].Position.Y.Offset-fromPoint[4].Position.Y.Offset)

					for lineCount = math.min(fromPoint[4].Position.X.Offset+1,toPoint[4].Position.X.Offset),toPoint[4].Position.X.Offset do
						if deltaX == 0 and deltaY == 0 then return end
						local riseNow = math.floor(currentRise)
						local line = lines[lineCount+3]
						if line then
							if totalRise+riseNow > maxRise then riseNow = maxRise-totalRise end
							if math.sign(slope) == -1 then
								line.Position = UDim2.new(0,lineCount+2,0,fromPoint[4].Position.Y.Offset + -(totalRise+riseNow)+2)
							else
								line.Position = UDim2.new(0,lineCount+2,0,fromPoint[4].Position.Y.Offset + totalRise+2)
							end
							line.Size = UDim2.new(0,1,0,math.max(riseNow,1))
						end
						totalRise = totalRise + riseNow
						currentRise = currentRise - riseNow + math.abs(slope)

						local envPercent = (lineCount-fromPoint[4].Position.X.Offset)/(toPoint[4].Position.X.Offset-fromPoint[4].Position.X.Offset)
						local envLerp = fromEnvelope+(nextEnvelope-fromEnvelope)*envPercent
						local relativeSize = (envLerp/10)*numberLineSize.Y						

						local line = eLines[lineCount + 3]
						if line then
							line.Position = UDim2.new(0,lineCount+2,0,lines[lineCount+3].Position.Y.Offset-math.floor(relativeSize))
							line.Size = UDim2.new(0,1,0,math.floor(relativeSize*2))
						end
					end
				end
			end
			newMt.Redraw = redraw



			local function loadSequence(self,seq)
				resetSequence = seq
				for i,v in pairs(points) do if v[4] then v[4]:Destroy() end end
				points = {}
				for i,v in pairs(seq.Keypoints) do
					local maxEnvelope = math.min(v.Value,10-v.Value)
					local newPoint = {v.Value,v.Time,math.min(v.Envelope,maxEnvelope)}
					newPoint[4] = placePoint(newPoint)
					table.insert(points,newPoint)
				end
				beginPoint = points[1]
				endPoint = points[#points]
				currentlySelected = nil
				redraw()
				envelopeDragTop.Visible = false
				envelopeDragBottom.Visible = false
			end
			newMt.SetSequence = loadSequence

			timeBox.FocusLost:Connect(function()
				local point = currentPoint
				local num = tonumber(timeBox.Text)
				if point and num and point ~= beginPoint and point ~= endPoint then
					num = math.clamp(num,0,1)
					point[2] = num
					redraw()
					buildSequence()
					updateInputs(point)
				end
			end)

			valueBox.FocusLost:Connect(function()
				local point = currentPoint
				local num = tonumber(valueBox.Text)
				if point and num then
					local oldEnvelope = point[3]
					num = math.clamp(num,0,10)
					point[1] = num
					local maxEnvelope = math.min(point[1],10-point[1])
					point[3] = math.min(oldEnvelope,maxEnvelope)
					redraw()
					buildSequence()
					updateInputs(point)
				end
			end)

			envelopeBox.FocusLost:Connect(function()
				local point = currentPoint
				local num = tonumber(envelopeBox.Text)
				if point and num then
					num = math.clamp(num,0,5)
					local maxEnvelope = math.min(point[1],10-point[1])
					point[3] = math.min(num,maxEnvelope)
					redraw()
					buildSequence()
					updateInputs(point)
				end
			end)

			local function buttonAnimations(button,inverse)
				button.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then button.BackgroundTransparency = (inverse and 0.5 or 0.4) end end)
				button.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then button.BackgroundTransparency = (inverse and 1 or 0) end end)
			end

			numberLine.InputBegan:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and #points < 20 then

					if Lib.CheckMouseInGui(envelopeDragTop) or Lib.CheckMouseInGui(envelopeDragBottom) then return end

					for i, v in pairs(points) do
						if Lib.CheckMouseInGui(v[4].Select) then
							return
						end
					end

					local maxX = numberLine.AbsoluteSize.X - 1
					local relativeX = (input.Position.X - numberLine.AbsolutePosition.X)
					if relativeX < 0 then relativeX = 0 end
					if relativeX > maxX then relativeX = maxX end

					local maxY = numberLine.AbsoluteSize.Y - 1
					local relativeY = (input.Position.Y - numberLine.AbsolutePosition.Y)
					if relativeY < 0 then relativeY = 0 end
					if relativeY > maxY then relativeY = maxY end

					local raw = relativeX / maxX
					local newPoint = {10 - (relativeY / maxY) * 10, raw, 0}
					newPoint[4] = placePoint(newPoint)
					table.insert(points, newPoint)
					redraw()
					buildSequence()
				end
			end)

			deleteButton.MouseButton1Click:Connect(function()
				if currentPoint and currentPoint ~= beginPoint and currentPoint ~= endPoint then
					for i,v in pairs(points) do
						if v == currentPoint then
							v[4]:Destroy()
							table.remove(points,i)
							break
						end
					end
					currentlySelected = nil
					redraw()
					buildSequence()
					updateInputs(points[1])
				end
			end)

			resetButton.MouseButton1Click:Connect(function()
				if resetSequence then
					newMt:SetSequence(resetSequence)
					buildSequence()
				end
			end)

			closeButton.MouseButton1Click:Connect(function()
				window:Close()
			end)

			buttonAnimations(deleteButton)
			buttonAnimations(resetButton)
			buttonAnimations(closeButton)

			placePoints()
			redraw()

			newMt.Show = function(self)
				window:Show()
			end

			return newMt
		end

		return {new = new}
	end)()

	Lib.ColorSequenceEditor = (function() -- TODO: Convert to newer class model
		local function new()
			local newMt = setmetatable({},{})
			newMt.OnSelect = Lib.Signal.new()
			newMt.OnCancel = Lib.Signal.new()
			newMt.OnPreview = Lib.Signal.new()
			newMt.OnPickColor = Lib.Signal.new()

			local guiContents = create({
				{1,"Frame",{BackgroundColor3=Color3.new(0.17647059261799,0.17647059261799,0.17647059261799),BorderSizePixel=0,ClipsDescendants=true,Name="Content",Position=UDim2.new(0,0,0,20),Size=UDim2.new(1,0,1,-20),}},
				{2,"Frame",{BackgroundColor3=Color3.new(0.17647059261799,0.17647059261799,0.17647059261799),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),Name="ColorLine",Parent={1},Position=UDim2.new(0,10,0,5),Size=UDim2.new(1,-20,0,70),}},
				{3,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Name="Gradient",Parent={2},Size=UDim2.new(1,0,1,0),}},
				{4,"UIGradient",{Parent={3},}},
				{5,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Name="Arrows",Parent={1},Position=UDim2.new(0,1,0,73),Size=UDim2.new(1,-2,0,16),}},
				{6,"Frame",{BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=0.5,BorderSizePixel=0,Name="Cursor",Parent={1},Position=UDim2.new(0,10,0,0),Size=UDim2.new(0,1,0,80),}},
				{7,"Frame",{BackgroundColor3=Color3.new(0.14901961386204,0.14901961386204,0.14901961386204),BorderColor3=Color3.new(0.12549020349979,0.12549020349979,0.12549020349979),Name="Time",Parent={1},Position=UDim2.new(0,40,0,95),Size=UDim2.new(0,100,0,20),}},
				{8,"TextBox",{BackgroundColor3=Color3.new(0.25098040699959,0.25098040699959,0.25098040699959),BackgroundTransparency=1,BorderColor3=Color3.new(0.37647062540054,0.37647062540054,0.37647062540054),ClipsDescendants=true,Font=3,Name="Input",Parent={7},Position=UDim2.new(0,2,0,0),Size=UDim2.new(0,98,0,20),Text="0",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=0,}},
				{9,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={7},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Time",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
				{10,"Frame",{BackgroundColor3=Color3.new(1,1,1),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),Name="ColorBox",Parent={1},Position=UDim2.new(0,220,0,95),Size=UDim2.new(0,20,0,20),}},
				{11,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Title",Parent={10},Position=UDim2.new(0,-40,0,0),Size=UDim2.new(0,34,1,0),Text="Color",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,TextXAlignment=1,}},
				{12,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2352941185236,0.2352941185236,0.2352941185236),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),BorderSizePixel=0,Font=3,Name="Close",Parent={1},Position=UDim2.new(1,-90,0,95),Size=UDim2.new(0,80,0,20),Text="Close",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,}},
				{13,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2352941185236,0.2352941185236,0.2352941185236),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),BorderSizePixel=0,Font=3,Name="Reset",Parent={1},Position=UDim2.new(1,-180,0,95),Size=UDim2.new(0,80,0,20),Text="Reset",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,}},
				{14,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2352941185236,0.2352941185236,0.2352941185236),BorderColor3=Color3.new(0.21568627655506,0.21568627655506,0.21568627655506),BorderSizePixel=0,Font=3,Name="Delete",Parent={1},Position=UDim2.new(0,280,0,95),Size=UDim2.new(0,80,0,20),Text="Delete",TextColor3=Color3.new(0.86274516582489,0.86274516582489,0.86274516582489),TextSize=14,}},
				{15,"Frame",{BackgroundTransparency=1,Name="Arrow",Parent={1},Size=UDim2.new(0,16,0,16),Visible=false,}},
				{16,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={15},Position=UDim2.new(0,8,0,3),Size=UDim2.new(0,1,0,2),}},
				{17,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={15},Position=UDim2.new(0,7,0,5),Size=UDim2.new(0,3,0,2),}},
				{18,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={15},Position=UDim2.new(0,6,0,7),Size=UDim2.new(0,5,0,2),}},
				{19,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={15},Position=UDim2.new(0,5,0,9),Size=UDim2.new(0,7,0,2),}},
				{20,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={15},Position=UDim2.new(0,4,0,11),Size=UDim2.new(0,9,0,2),}},
			})
			local window = Lib.Window.new()
			window.Resizable = false
			window:Resize(650,150)
			window:SetTitle("ColorSequence Editor")
			newMt.Window = window
			newMt.Gui = window.Gui
			for i,v in pairs(guiContents:GetChildren()) do
				v.Parent = window.GuiElems.Content
			end
			local gui = window.Gui
			local pickerGui = gui.Main
			local pickerTopBar = pickerGui.TopBar
			local pickerFrame = pickerGui.Content
			local colorLine = pickerFrame.ColorLine
			local gradient = colorLine.Gradient.UIGradient
			local arrowFrame = pickerFrame.Arrows
			local arrow = pickerFrame.Arrow
			local cursor = pickerFrame.Cursor
			local timeBox = pickerFrame.Time.Input
			local colorBox = pickerFrame.ColorBox
			local deleteButton = pickerFrame.Delete
			local resetButton = pickerFrame.Reset
			local closeButton = pickerFrame.Close
			local topClose = pickerTopBar.Close

			local user = service.UserInputService
			local mouse = service.Players.LocalPlayer:GetMouse()

			local colors = {{Color3.new(1,0,1),0},{Color3.new(0.2,0.9,0.2),0.2},{Color3.new(0.4,0.5,0.9),0.7},{Color3.new(0.6,1,1),1}}
			local resetSequence = nil

			local beginPoint = colors[1]
			local endPoint = colors[#colors]

			local currentlySelected = nil
			local currentPoint = nil

			local sequenceLine = Instance.new("Frame")
			sequenceLine.BorderSizePixel = 0
			sequenceLine.Size = UDim2.new(0,1,1,0)

			newMt.Sequence = ColorSequence.new(Color3.new(1,1,1))
			local function buildSequence(noupdate)
				local newPoints = {}
				table.sort(colors,function(a,b) return a[2] < b[2] end)
				for i,v in pairs(colors) do
					table.insert(newPoints,ColorSequenceKeypoint.new(v[2],v[1]))
				end
				newMt.Sequence = ColorSequence.new(newPoints)
				if not noupdate then newMt.OnSelect:Fire(newMt.Sequence) end
			end

			local function round(num,places)
				local multi = 10^places
				return math.floor(num*multi + 0.5)/multi
			end

			local function updateInputs(point)
				if point then
					currentPoint = point
					local raw = point[2]
					timeBox.Text = round(raw,(raw < 0.01 and 5) or (raw < 0.1 and 4) or 3)
					colorBox.BackgroundColor3 = point[1]
				end
			end

			local function placeArrow(ind,point)
				local newArrow = arrow:Clone()
				newArrow.Position = UDim2.new(0,ind-1,0,0)
				newArrow.Visible = true
				newArrow.Parent = arrowFrame

				newArrow.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
						cursor.Visible = true
						cursor.Position = UDim2.new(0, 9 + newArrow.Position.X.Offset, 0, 0)
					end

					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						updateInputs(point)
						if point == beginPoint or point == endPoint or currentlySelected then return end

						local mouseEvent, releaseEvent
						currentlySelected = true

						releaseEvent = user.InputEnded:Connect(function(input)
							if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
							mouseEvent:Disconnect()
							releaseEvent:Disconnect()
							currentlySelected = nil
							cursor.Visible = false
						end)

						mouseEvent = user.InputChanged:Connect(function(input)
							if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
								local maxSize = colorLine.AbsoluteSize.X - 1
								local relativeX = (input.Position.X - colorLine.AbsolutePosition.X)
								if relativeX < 0 then relativeX = 0 end
								if relativeX > maxSize then relativeX = maxSize end
								local raw = relativeX / maxSize
								point[2] = relativeX / maxSize
								updateInputs(point)
								cursor.Visible = true
								cursor.Position = UDim2.new(0, 9 + newArrow.Position.X.Offset, 0, 0)
								buildSequence()
								newMt:Redraw()
							end
						end)
					end
				end)

				newArrow.InputEnded:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
						cursor.Visible = false
					end
				end)



				return newArrow
			end

			local function placeArrows()
				for i,v in pairs(colors) do
					v[3] = placeArrow(math.floor((colorLine.AbsoluteSize.X-1) * v[2]) + 1,v)
				end
			end

			local function redraw(self)
				gradient.Color = newMt.Sequence or ColorSequence.new(Color3.new(1,1,1))

				for i = 2,#colors do
					local nextColor = colors[i]
					local endPos = math.floor((colorLine.AbsoluteSize.X-1) * nextColor[2]) + 1
					nextColor[3].Position = UDim2.new(0,endPos,0,0)
				end		
			end
			newMt.Redraw = redraw

			local function loadSequence(self,seq)
				resetSequence = seq
				for i,v in pairs(colors) do if v[3] then v[3]:Destroy() end end
				colors = {}
				currentlySelected = nil
				for i,v in pairs(seq.Keypoints) do
					local newPoint = {v.Value,v.Time}
					newPoint[3] = placeArrow(v.Time,newPoint)
					table.insert(colors,newPoint)
				end
				beginPoint = colors[1]
				endPoint = colors[#colors]
				currentlySelected = nil
				updateInputs(colors[1])
				buildSequence(true)
				redraw()
			end
			newMt.SetSequence = loadSequence

			local function buttonAnimations(button,inverse)
				button.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then button.BackgroundTransparency = (inverse and 0.5 or 0.4) end end)
				button.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then button.BackgroundTransparency = (inverse and 1 or 0) end end)
			end

			colorLine.InputBegan:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and #colors < 20 then
					local maxSize = colorLine.AbsoluteSize.X - 1
					local relativeX = (input.Position.X - colorLine.AbsolutePosition.X)
					if relativeX < 0 then relativeX = 0 end
					if relativeX > maxSize then relativeX = maxSize end

					local raw = relativeX / maxSize
					local fromColor = nil
					local toColor = nil
					for i, col in pairs(colors) do
						if col[2] >= raw then
							fromColor = colors[math.max(i - 1, 1)]
							toColor = colors[i]
							break
						end
					end
					local lerpColor = fromColor[1]:lerp(toColor[1], (raw - fromColor[2]) / (toColor[2] - fromColor[2]))
					local newPoint = {lerpColor, raw}
					newPoint[3] = placeArrow(newPoint[2], newPoint)
					table.insert(colors, newPoint)
					updateInputs(newPoint)
					buildSequence()
					redraw()
				end
			end)

			colorLine.InputChanged:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					local maxSize = colorLine.AbsoluteSize.X - 1
					local relativeX = (input.Position.X - colorLine.AbsolutePosition.X)
					if relativeX < 0 then relativeX = 0 end
					if relativeX > maxSize then relativeX = maxSize end
					cursor.Visible = true
					cursor.Position = UDim2.new(0, 10 + relativeX, 0, 0)
				end
			end)

			colorLine.InputEnded:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					local inArrow = false
					for i, v in pairs(colors) do
						if Lib.CheckMouseInGui(v[3]) then
							inArrow = v[3]
						end
					end
					cursor.Visible = inArrow and true or false
					if inArrow then cursor.Position = UDim2.new(0, 9 + inArrow.Position.X.Offset, 0, 0) end
				end
			end)

			timeBox:GetPropertyChangedSignal("Text"):Connect(function()
				local point = currentPoint
				local num = tonumber(timeBox.Text)
				if point and num and point ~= beginPoint and point ~= endPoint then
					num = math.clamp(num,0,1)
					point[2] = num
					buildSequence()
					redraw()
				end
			end)

			colorBox.InputBegan:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
					local editor = newMt.ColorPicker
					if not editor then
						editor = Lib.ColorPicker.new()
						editor.Window:SetTitle("ColorSequence Color Picker")

						editor.OnSelect:Connect(function(col)
							if currentPoint then
								currentPoint[1] = col
							end
							buildSequence()
							redraw()
						end)

						newMt.ColorPicker = editor
					end

					editor.Window:ShowAndFocus()
				end
			end)

			deleteButton.MouseButton1Click:Connect(function()
				if currentPoint and currentPoint ~= beginPoint and currentPoint ~= endPoint then
					for i,v in pairs(colors) do
						if v == currentPoint then
							v[3]:Destroy()
							table.remove(colors,i)
							break
						end
					end
					currentlySelected = nil
					updateInputs(colors[1])
					buildSequence()
					redraw()
				end
			end)

			resetButton.MouseButton1Click:Connect(function()
				if resetSequence then
					newMt:SetSequence(resetSequence)
				end
			end)

			closeButton.MouseButton1Click:Connect(function()
				window:Close()
			end)

			topClose.MouseButton1Click:Connect(function()
				window:Close()
			end)

			buttonAnimations(deleteButton)
			buttonAnimations(resetButton)
			buttonAnimations(closeButton)

			placeArrows()
			redraw()

			newMt.Show = function(self)
				window:Show()
			end

			return newMt
		end

		return {new = new}
	end)()

	Lib.ViewportTextBox = (function()
		local textService = service.TextService

		local props = {
			OffsetX = 0,
			TextBox = PH,
			CursorPos = -1,
			Gui = PH,
			View = PH
		}
		local funcs = {}
		funcs.Update = function(self)
			local cursorPos = self.CursorPos or -1
			local text = self.TextBox.Text
			if text == "" then self.TextBox.Position = UDim2.new(0,0,0,0) return end
			if cursorPos == -1 then return end

			local cursorText = text:sub(1,cursorPos-1)
			local pos = nil
			local leftEnd = -self.TextBox.Position.X.Offset
			local rightEnd = leftEnd + self.View.AbsoluteSize.X

			local totalTextSize = textService:GetTextSize(text,self.TextBox.TextSize,self.TextBox.Font,Vector2.new(999999999,100)).X
			local cursorTextSize = textService:GetTextSize(cursorText,self.TextBox.TextSize,self.TextBox.Font,Vector2.new(999999999,100)).X

			if cursorTextSize > rightEnd then
				pos = math.max(-1,cursorTextSize - self.View.AbsoluteSize.X + 2)
			elseif cursorTextSize < leftEnd then
				pos = math.max(-1,cursorTextSize-2)
			elseif totalTextSize < rightEnd then
				pos = math.max(-1,totalTextSize - self.View.AbsoluteSize.X + 2)
			end

			if pos then
				self.TextBox.Position = UDim2.new(0,-pos,0,0)
				self.TextBox.Size = UDim2.new(1,pos,1,0)
			end
		end

		funcs.GetText = function(self)
			return self.TextBox.Text
		end

		funcs.SetText = function(self,text)
			self.TextBox.Text = text
		end

		local mt = getGuiMT(props,funcs)

		local function convert(textbox)
			local obj = initObj(props,mt)

			local view = Instance.new("Frame")
			view.BackgroundTransparency = textbox.BackgroundTransparency
			view.BackgroundColor3 = textbox.BackgroundColor3
			view.BorderSizePixel = textbox.BorderSizePixel
			view.BorderColor3 = textbox.BorderColor3
			view.Position = textbox.Position
			view.Size = textbox.Size
			view.ClipsDescendants = true
			view.Name = textbox.Name
			textbox.BackgroundTransparency = 1
			textbox.Position = UDim2.new(0,0,0,0)
			textbox.Size = UDim2.new(1,0,1,0)
			textbox.TextXAlignment = Enum.TextXAlignment.Left
			textbox.Name = "Input"

			obj.TextBox = textbox
			obj.View = view
			obj.Gui = view

			textbox.Changed:Connect(function(prop)
				if prop == "Text" or prop == "CursorPosition" or prop == "AbsoluteSize" then
					local cursorPos = obj.TextBox.CursorPosition
					if cursorPos ~= -1 then obj.CursorPos = cursorPos end
					obj:Update()
				end
			end)

			obj:Update()

			view.Parent = textbox.Parent
			textbox.Parent = view

			return obj
		end

		local function new()
			local textBox = Instance.new("TextBox")
			textBox.Active = true
			textBox.Size = UDim2.new(0,100,0,20)
			textBox.BackgroundColor3 = Settings.Theme.TextBox
			textBox.BorderColor3 = Settings.Theme.Outline3
			textBox.ClearTextOnFocus = false
			textBox.TextColor3 = Settings.Theme.Text
			textBox.Font = Enum.Font.SourceSans
			textBox.TextSize = 14
			textBox.Text = ""
			return convert(textBox)
		end

		return {new = new, convert = convert}
	end)()

	Lib.Label = (function()
		local props,funcs = {},{}

		local mt = getGuiMT(props,funcs)

		local function new()
			local label = Instance.new("TextLabel")
			label.BackgroundTransparency = 1
			label.TextXAlignment = Enum.TextXAlignment.Left
			label.TextColor3 = Settings.Theme.Text
			label.TextTransparency = 0.1
			label.Size = UDim2.new(0,100,0,20)
			label.Font = Enum.Font.SourceSans
			label.TextSize = 14

			local obj = setmetatable({
				Gui = label
			},mt)
			return obj
		end

		return {new = new}
	end)()

	Lib.Frame = (function()
		local props,funcs = {},{}

		local mt = getGuiMT(props,funcs)

		local function new()
			local fr = Instance.new("Frame")
			fr.BackgroundColor3 = Settings.Theme.Main1
			fr.BorderColor3 = Settings.Theme.Outline1
			fr.Size = UDim2.new(0,50,0,50)

			local obj = setmetatable({
				Gui = fr
			},mt)
			return obj
		end

		return {new = new}
	end)()

	Lib.Button = (function()
		local props = {
			Gui = PH,
			Anim = PH,
			Disabled = false,
			OnClick = SIGNAL,
			OnDown = SIGNAL,
			OnUp = SIGNAL,
			AllowedButtons = {1}
		}
		local funcs = {}
		local tableFind = table.find

		funcs.Trigger = function(self,event,button)
			if not self.Disabled and tableFind(self.AllowedButtons,button) then
				self["On"..event]:Fire(button)
			end
		end

		funcs.SetDisabled = function(self,dis)
			self.Disabled = dis

			if dis then
				self.Anim:Disable()
				self.Gui.TextTransparency = 0.5
			else
				self.Anim.Enable()
				self.Gui.TextTransparency = 0
			end
		end

		local mt = getGuiMT(props,funcs)

		local function new()
			local b = Instance.new("TextButton")
			b.AutoButtonColor = false
			b.TextColor3 = Settings.Theme.Text
			b.TextTransparency = 0.1
			b.Size = UDim2.new(0,100,0,20)
			b.Font = Enum.Font.SourceSans
			b.TextSize = 14
			b.BackgroundColor3 = Settings.Theme.Button
			b.BorderColor3 = Settings.Theme.Outline2

			local obj = initObj(props,mt)
			obj.Gui = b
			obj.Anim = Lib.ButtonAnim(b,{Mode = 2, StartColor = Settings.Theme.Button, HoverColor = Settings.Theme.ButtonHover, PressColor = Settings.Theme.ButtonPress, OutlineColor = Settings.Theme.Outline2})

			b.MouseButton1Click:Connect(function() obj:Trigger("Click",1) end)
			b.MouseButton1Down:Connect(function() obj:Trigger("Down",1) end)
			b.MouseButton1Up:Connect(function() obj:Trigger("Up",1) end)

			b.MouseButton2Click:Connect(function() obj:Trigger("Click",2) end)
			b.MouseButton2Down:Connect(function() obj:Trigger("Down",2) end)
			b.MouseButton2Up:Connect(function() obj:Trigger("Up",2) end)

			return obj
		end

		return {new = new}
	end)()

	Lib.DropDown = (function()
		local props = {
			Gui = PH,
			Anim = PH,
			Context = PH,
			Selected = PH,
			Disabled = false,
			CanBeEmpty = true,
			Options = {},
			GuiElems = {},
			OnSelect = SIGNAL
		}
		local funcs = {}

		funcs.Update = function(self)
			local options = self.Options

			if #options > 0 then
				if not self.Selected then
					if not self.CanBeEmpty then
						self.Selected = options[1]
						self.GuiElems.Label.Text = options[1]
					else
						self.GuiElems.Label.Text = "- Select -"
					end
				else
					self.GuiElems.Label.Text = self.Selected
				end
			else
				self.GuiElems.Label.Text = "- Select -"
			end
		end

		funcs.ShowOptions = function(self)
			local context = self.Context

			context.Width = self.Gui.AbsoluteSize.X
			context.ReverseYOffset = self.Gui.AbsoluteSize.Y
			context:Show(self.Gui.AbsolutePosition.X, self.Gui.AbsolutePosition.Y + context.ReverseYOffset)
		end

		funcs.SetOptions = function(self,opts)
			self.Options = opts

			local context = self.Context
			local options = self.Options
			context:Clear()

			local onClick = function(option) self.Selected = option self.OnSelect:Fire(option) self:Update() end

			if self.CanBeEmpty then
				context:Add({Name = "- Select -", function() self.Selected = nil self.OnSelect:Fire(nil) self:Update() end})
			end

			for i = 1,#options do
				context:Add({Name = options[i], OnClick = onClick})
			end

			self:Update()
		end

		funcs.SetSelected = function(self,opt)
			self.Selected = type(opt) == "number" and self.Options[opt] or opt
			self:Update()
		end

		local mt = getGuiMT(props,funcs)

		local function new()
			local f = Instance.new("TextButton")
			f.AutoButtonColor = false
			f.Text = ""
			f.Size = UDim2.new(0,100,0,20)
			f.BackgroundColor3 = Settings.Theme.TextBox
			f.BorderColor3 = Settings.Theme.Outline3

			local label = Lib.Label.new()
			label.Position = UDim2.new(0,2,0,0)
			label.Size = UDim2.new(1,-22,1,0)
			label.TextTruncate = Enum.TextTruncate.AtEnd
			label.Parent = f
			local arrow = create({
				{1,"Frame",{BackgroundTransparency=1,Name="EnumArrow",Position=UDim2.new(1,-16,0,2),Size=UDim2.new(0,16,0,16),}},
				{2,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={1},Position=UDim2.new(0,8,0,9),Size=UDim2.new(0,1,0,1),}},
				{3,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={1},Position=UDim2.new(0,7,0,8),Size=UDim2.new(0,3,0,1),}},
				{4,"Frame",{BackgroundColor3=Color3.new(0.86274510622025,0.86274510622025,0.86274510622025),BorderSizePixel=0,Parent={1},Position=UDim2.new(0,6,0,7),Size=UDim2.new(0,5,0,1),}},
			})
			arrow.Parent = f

			local obj = initObj(props,mt)
			obj.Gui = f
			obj.Anim = Lib.ButtonAnim(f,{Mode = 2, StartColor = Settings.Theme.TextBox, LerpTo = Settings.Theme.Button, LerpDelta = 0.15})
			obj.Context = Lib.ContextMenu.new()
			obj.Context.Iconless = true
			obj.Context.MaxHeight = 200
			obj.Selected = nil
			obj.GuiElems = {Label = label}
			f.MouseButton1Down:Connect(function() obj:ShowOptions() end)
			obj:Update()
			return obj
		end

		return {new = new}
	end)()

	Lib.ClickSystem = (function()
		local props = {
			LastItem = PH,
			OnDown = SIGNAL,
			OnRelease = SIGNAL,
			AllowedButtons = {1},
			Combo = 0,
			MaxCombo = 2,
			ComboTime = 0.5,
			Items = {},
			ItemCons = {},
			ClickId = -1,
			LastButton = ""
		}
		local funcs = {}
		local tostring = tostring

		local disconnect = function(con)
			local pos = table.find(con.Signal.Connections,con)
			if pos then table.remove(con.Signal.Connections,pos) end
		end

		funcs.Trigger = function(self, item, button, X, Y)
			if table.find(self.AllowedButtons, button) then
				if self.LastButton ~= button or self.LastItem ~= item or self.Combo == self.MaxCombo or tick() - self.ClickId > self.ComboTime then
					self.Combo = 0
					self.LastButton = button
					self.LastItem = item
				end

				self.Combo = self.Combo + 1
				self.ClickId = tick()

				task.spawn(function()
					if self.InputDown then
						self.InputDown = false
					else
						self.InputDown = tick()

						local Connection = item.MouseButton1Up:Once(function()
							self.InputDown = false
						end)

						while self.InputDown and not Explorer.Dragging do
							if (tick() - self.InputDown) >= 0.4 then
								self.InputDown = false
								self["OnRelease"]:Fire(item, self.Combo, 2, Vector2.new(X, Y))
								break
							end;task.wait()
						end
					end
				end)

				local release
				release = service.UserInputService.InputEnded:Connect(function(input)
					if input.UserInputType == Enum.UserInputType["MouseButton" .. button] then
						release:Disconnect()
						if Lib.CheckMouseInGui(item) and self.LastButton == button and self.LastItem == item then
							self.InputDown = false -- infinite yield dev forgot to do this, and ended up OnRelease fired twice ??
							self["OnRelease"]:Fire(item,self.Combo,button)
						end
					end
				end)

				self["OnDown"]:Fire(item,self.Combo,button)
			end
		end

		funcs.Add = function(self,item)
			if table.find(self.Items,item) then return end

			local cons = {}
			cons[1] = item.InputBegan:Connect(function(input)
				if input.UserInputState ~= Enum.UserInputState.Begin then return end
				local kind = input.UserInputType
				if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.MouseButton2 then
					if Lib.TouchGesture.inside(item,input.Position) and (not self.TouchAccept or self.TouchAccept(item,input.Position)) then
						self:Trigger(item,kind == Enum.UserInputType.MouseButton1 and 1 or 2,input.Position.X,input.Position.Y)
					end
				end
			end)
			cons[2] = Lib.TouchGesture.bind(item,service.UserInputService,{
				accept=function(pos) return not self.TouchAccept or self.TouchAccept(item,pos) end,
				begin=function() return {identity=self.TouchIdentity and self.TouchIdentity(item),pan=self.TouchPanStart and self.TouchPanStart()} end,
				pan=function(dx,dy,ctx,input,elapsed)
					if not ctx.mode then
						ctx.mode=Lib.GestureMode.choose(ctx.mode,elapsed,self.TouchDragStart~=nil)
						if ctx.mode=="drag" then
							ctx.cancelDrag=self.TouchDragStart(item,input,ctx.identity,dx,dy)
							if not ctx.cancelDrag then ctx.mode="scroll" end
						end
					end
					if ctx.mode=="scroll" and self.TouchPan then self.TouchPan(dx,dy,ctx.pan) end
				end,
				cancel=function(ctx) if ctx and ctx.cancelDrag then ctx.cancelDrag() end end,
				tap=function(input,ctx,duration)
					if self.TouchAccept and not self.TouchAccept(item,input.Position) then return end
					if self.TouchIdentity and self.TouchIdentity(item)~=ctx.identity then return end
					local button=duration>=0.5 and table.find(self.AllowedButtons,2) and 2 or 1
					if not table.find(self.AllowedButtons,button) then return end
					if self.LastButton~=button or self.LastItem~=item or self.LastTouchIdentity~=ctx.identity or self.Combo>=self.MaxCombo or tick()-self.ClickId>self.ComboTime then self.Combo=0 end
					self.LastButton,self.LastItem,self.LastTouchIdentity=button,item,ctx.identity
					self.Combo+=1; self.ClickId=tick()
					self.OnDown:Fire(item,self.Combo,button)
					self.OnRelease:Fire(item,self.Combo,button,Vector2.new(input.Position.X,input.Position.Y))
				end
			})

			self.ItemCons[item] = cons
			self.Items[#self.Items+1] = item
		end

		funcs.Remove = function(self,item)
			local ind = table.find(self.Items,item)
			if not ind then return end

			for i,v in pairs(self.ItemCons[item]) do
				v:Disconnect()
			end
			self.ItemCons[item] = nil
			table.remove(self.Items,ind)
		end

		local mt = {__index = funcs}

		local function new()
			local obj = initObj(props,mt)

			return obj
		end

		return {new = new}
	end)()

	return Lib
end

return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end,
["ModelViewer"] = function()
--[[
	Model Viewer App Module
	
	A model viewer :3
]]

-- Common Locals
local Main,Lib,Apps,Settings -- Main Containers
local Explorer, Properties, ScriptViewer, ModelViewer, Notebook -- Major Apps
local API,RMD,env,service,plr,create,createSimple -- Main Locals

local function initDeps(data)
	Main = data.Main
	Lib = data.Lib
	Apps = data.Apps
	Settings = data.Settings

	API = data.API
	RMD = data.RMD
	env = data.env
	service = data.service
	plr = data.plr
	create = data.create
	createSimple = data.createSimple
end

local function initAfterMain()
	Explorer = Apps.Explorer
	Properties = Apps.Properties
	ScriptViewer = Apps.ScriptViewer
	Notebook = Apps.Notebook
end

local function getPath(obj)
	if obj.Parent == nil then
		return "Nil parented"
	else
		return Explorer.GetInstancePath(obj)
	end
end

local function main()
	local RunService = game:GetService("RunService")
	local UserInputService = game:GetService("UserInputService")
	
	local ModelViewer = {
		EnableInputCamera = true,
		IsViewing = false,
		AutoRefresh = false,
		ZoomMultiplier = 2,
		AutoRotate = true,
		RotationSpeed = 0.01,
		RefreshRate = 30 -- hertz
	}
	
	local window, viewportFrame, pathLabel, settingsButton
	local model, camera, originalModel
	
	
	ModelViewer.StopViewModel = function(updating)
		if updating then
			viewportFrame:FindFirstChildOfClass("Model"):Destroy()
		else
			if camera then camera = nil end
			if model then model = nil end
			viewportFrame:ClearAllChildren()
			
			ModelViewer.IsViewing = false
			window:SetTitle("3D Preview")
			pathLabel.Gui.Text = ""
		end
	end

	ModelViewer.ViewModel = function(item, updating)
		if not item then return end
		ModelViewer.StopViewModel(updating)
		
		if item ~= workspace and not item:IsA("Terrain") then
			-- why Model == workspace
			-- wtf?
			
			if item:IsA("BasePart") and not item:IsA("Model") then			
				model = Instance.new("Model")
				model.Parent = viewportFrame

				local clone = item:Clone()
				clone.Parent = model
				model.PrimaryPart = clone
				model:SetPrimaryPartCFrame(CFrame.new(0, 0, 0))
			elseif item:IsA("Model") then
				item.Archivable = true

			--[[if not item.PrimaryPart then
				pathLabel.Gui.Text = "Failed to view model: No PrimaryPart is found."
				return
			end]]
				if #item:GetChildren() == 0 then return end
				
				model = item:Clone()
				model.Parent = viewportFrame

				-- fallback
				if not model.PrimaryPart then
					local found = false
					for _, child in model:GetDescendants() do
						if child:IsA("BasePart") then
							model.PrimaryPart = child
							model:SetPrimaryPartCFrame(CFrame.new(0, 0, 0))
							found = true
							break
						end
					end
					if not found then
						model:Destroy()
						model = nil
						return
					end
				end
			else
				return
			end
		end
		
		originalModel = item
		
		if ModelViewer.AutoRefresh and not updating then
			task.spawn(function()
				while model and ModelViewer.AutoRefresh do
					
					ModelViewer.ViewModel(originalModel, true)
					task.wait(1 / ModelViewer.RefreshRate)
				end
			end)
		end
		
		if not updating then
			camera = Instance.new("Camera")
			viewportFrame.CurrentCamera = camera

			camera.Parent = viewportFrame
			camera.FieldOfView = 60
			
			window:SetTitle(item.Name.." - 3D Preview")
			pathLabel.Gui.Text = "path: " .. getPath(originalModel)
			window:Show()
			ModelViewer.IsViewing = true
		end
	end

	ModelViewer.Init = function()
		window = Lib.Window.new()
		window:SetTitle("3D Preview")
		window:Resize(350,200)
		ModelViewer.Window =  window
		
		viewportFrame = Instance.new("ViewportFrame")
		viewportFrame.Parent = window.GuiElems.Content
		viewportFrame.BackgroundTransparency = 1
		viewportFrame.Size = UDim2.new(1,0,1,0)
		
		pathLabel = Lib.Label.new()
		pathLabel.Gui.Parent = window.GuiElems.Content
		pathLabel.Gui.AnchorPoint = Vector2.new(0,1)
		pathLabel.Gui.Text = ""
		pathLabel.Gui.TextSize = 12
		pathLabel.Gui.TextTransparency = 0.8
		pathLabel.Gui.Position = UDim2.new(0,1,1,0)
		pathLabel.Gui.Size = UDim2.new(1,-1,0,15)
		pathLabel.Gui.BackgroundTransparency = 1
		
		settingsButton = Instance.new("ImageButton",window.GuiElems.Content)
		settingsButton.AnchorPoint = Vector2.new(1,0)
		settingsButton.BackgroundTransparency = 1
		settingsButton.Size = UDim2.new(0,15,0,15)
		settingsButton.Position = UDim2.new(1,-3,0,3)
		settingsButton.Image = "rbxassetid://6578871732"
		settingsButton.ImageTransparency = 0.5
		-- mobile input check
		if UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
			settingsButton.Visible = true
		else
			settingsButton.Visible = false
		end

		local rotationX, rotationY = -15, 0
		local distance = 10
		local dragging = false
		local hovering = false
		local lastpos = Vector2.zero

		viewportFrame.InputBegan:Connect(function(input)
			if not ModelViewer.EnableInputCamera then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				lastpos = input.Position
			elseif input.KeyCode == Enum.KeyCode.LeftShift then
				ModelViewer.ZoomMultiplier = 10
			end
		end)
		

		viewportFrame.MouseEnter:Connect(function()
			hovering = true
		end)
		viewportFrame.MouseLeave:Connect(function()
			hovering = false
		end)

		viewportFrame.InputEnded:Connect(function(input)
			if not ModelViewer.EnableInputCamera then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			elseif input.KeyCode == Enum.KeyCode.LeftShift then
				ModelViewer.ZoomMultiplier = 2
			end
		end)

		viewportFrame.InputChanged:Connect(function(input)
			if not ModelViewer.EnableInputCamera then return end
			if dragging and input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				local delta = input.Position - lastpos
				lastpos = input.Position

				rotationY -= delta.X * 0.01
				rotationX -= delta.Y * 0.01
				rotationX = math.clamp(rotationX, -math.pi/2 + 0.1, math.pi/2 - 0.1)
			end

			if input.UserInputType == Enum.UserInputType.MouseWheel and hovering then
				distance = math.clamp(distance - (input.Position.Z * ModelViewer.ZoomMultiplier), 0.1, math.huge)
			end
		end)

		RunService.RenderStepped:Connect(function()
			if camera and model then
				if not dragging and ModelViewer.AutoRotate then
					rotationY += ModelViewer.RotationSpeed
				end
				
				local center = model.PrimaryPart.Position
				local offset = CFrame.new(0, 0, distance)
				local rotation = CFrame.Angles(0, rotationY, 0) * CFrame.Angles(rotationX, 0, 0)

				local camCF = CFrame.new(center) * rotation * offset

				camera.CFrame = CFrame.lookAt(camCF.Position, center)
				
			end
		end)
		
		-- context stuffs
		local context = Lib.ContextMenu.new()
		
		local absoluteSize = context.Gui.AbsoluteSize
		context.MaxHeight = (absoluteSize.Y <= 600 and (absoluteSize.Y - 40)) or nil

		-- Registers
		context:Register("STOP",{Name = "Stop Viewing", OnClick = function()
			ModelViewer.StopViewModel()
		end})
		context:Register("EXIT",{Name = "Exit", OnClick = function()
			ModelViewer.StopViewModel()
			context:Hide()
			window:Hide()
		end})
		context:Register("COPY_PATH",{Name = "Copy Path", OnClick = function()
			if model then
				env.setclipboard(getPath(originalModel))
			end
		end})
		context:Register("REFRESH",{Name = "Refresh", OnClick = function()
			if originalModel then
				ModelViewer.ViewModel(originalModel)
			end
		end})
		context:Register("ENABLE_AUTO_REFRESH",{Name = "Enable Auto Refresh", OnClick = function()
			if originalModel then
				ModelViewer.AutoRefresh = true
				ModelViewer.ViewModel(originalModel)
			end
		end})
		context:Register("DISABLE_AUTO_REFRESH",{Name = "Disable Auto Refresh", OnClick = function()
			if originalModel then
				ModelViewer.AutoRefresh = false
				ModelViewer.ViewModel(originalModel)
			end
		end})
		context:Register("SAVE_INST",{Name = "Save to File", OnClick = function()
			if model then
				Lib.SaveAsPrompt("Place_"..game.PlaceId.."_"..originalModel.Name.."_"..os.time(), function(filename)
					window:SetTitle(originalModel.Name.." - Model Viewer - Saving")	
					
					local success, result = pcall(env.saveinstance,
					originalModel, filename,
						{
							Decompile = true,
							RemovePlayerCharacters = false
						}
					)
					
					if success then
						window:SetTitle(originalModel.Name.." - Model Viewer - Saved")
						context:Hide()
						task.wait(5)
						if model then
							window:SetTitle(originalModel.Name.." - Model Viewer")
						end
					else
						window:SetTitle(originalModel.Name.." - Model Viewer - Error")
						warn("Error while saving model: "..result)
						context:Hide()
						task.wait(5)
						if model then
							window:SetTitle(originalModel.Name.." - Model Viewer")
						end
					end
				end)
			end
		end})
		
		context:Register("ENABLE_AUTO_ROTATE",{Name = "Enable Auto Rotate", OnClick = function()
			ModelViewer.AutoRotate = true
			
		end})
		context:Register("DISABLE_AUTO_ROTATE",{Name = "Disable Auto Rotate", OnClick = function()
			ModelViewer.AutoRotate = false
		end})
		context:Register("LOCK_CAM",{Name = "Lock Camera", OnClick = function()
			ModelViewer.EnableInputCamera = false
		end})
		context:Register("UNLOCK_CAM",{Name = "Unlock Camera", OnClick = function()
			ModelViewer.EnableInputCamera = true
		end})
		
		context:Register("ZOOM_IN",{Name = "Zoom In", OnClick = function()
			distance = math.clamp(distance - (ModelViewer.ZoomMultiplier * 2), 2, math.huge)
		end})
		
		context:Register("ZOOM_OUT",{Name = "Zoom Out", OnClick = function()
			distance = math.clamp(distance + (ModelViewer.ZoomMultiplier * 2), 2, math.huge)
		end})
		
		local function ShowContext()
			context:Clear()

			context:AddRegistered("STOP", not ModelViewer.IsViewing)	
			context:AddRegistered("REFRESH", not ModelViewer.IsViewing)
			context:AddRegistered("COPY_PATH", not ModelViewer.IsViewing)
			context:AddRegistered("SAVE_INST", not ModelViewer.IsViewing)
			context:AddDivider()
			
			if env.isonmobile then
				context:AddRegistered("ZOOM_IN")
				context:AddRegistered("ZOOM_OUT")
				context:AddDivider()
			end

			if ModelViewer.AutoRotate then
				context:AddRegistered("DISABLE_AUTO_ROTATE")
			else
				context:AddRegistered("ENABLE_AUTO_ROTATE")
			end
			if ModelViewer.AutoRefresh then
				context:AddRegistered("DISABLE_AUTO_REFRESH")
			else
				context:AddRegistered("ENABLE_AUTO_REFRESH")
			end
			if ModelViewer.EnableInputCamera then
				context:AddRegistered("LOCK_CAM")
			else
				context:AddRegistered("UNLOCK_CAM")
			end

			context:AddDivider()

			context:AddRegistered("EXIT")

			context:Show()
		end
		
		local function HideContext()
			context:Hide()
		end
		
		viewportFrame.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton2 then
				ShowContext()
			elseif input.UserInputType == Enum.UserInputType.MouseButton1 and Lib.CheckMouseInGui(context.Gui) then
				HideContext()
			end
		end)
		settingsButton.MouseButton1Click:Connect(function()
			ShowContext()
		end)
	end

	return ModelViewer
end

-- TODO: Remove when open source
if gethsfuncs then
	_G.moduleData = {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
else
	return {InitDeps = initDeps, InitAfterMain = initAfterMain, Main = main}
end
end,
}
local MobileStartupCard = (function()
-- Responsive startup presentation. Existing GUI mount function is supplied by caller.
local Startup={}
local changes={"INTERFACE   •   compact controls", "TOUCH   •   swipe and hold gestures", "SIRE   •   verified source labels", "COPY   •   ordered code batches", "LANGUAGE   •   EN / PT / ES"}
function Startup.create(mount, initial)
    local gui=Instance.new('ScreenGui'); gui.Name='DeXStartup'; gui.IgnoreGuiInset=true; gui.ResetOnSpawn=false
    local card=Instance.new('Frame',gui); card.AnchorPoint=Vector2.new(.5,.5); card.Position=UDim2.fromScale(.5,.5); card.Size=UDim2.new(.9,0,0,244); card.BackgroundColor3=Color3.fromRGB(17,24,36); card.BorderSizePixel=0
    local limit=Instance.new('UISizeConstraint',card); limit.MaxSize=Vector2.new(460,244)
    local corner=Instance.new('UICorner',card); corner.CornerRadius=UDim.new(0,16)
    local stroke=Instance.new('UIStroke',card); stroke.Color=Color3.fromRGB(46,82,104); stroke.Thickness=1.2
    local gradient=Instance.new('UIGradient',card); gradient.Color=ColorSequence.new(Color3.fromRGB(24,38,56),Color3.fromRGB(14,20,31)); gradient.Rotation=24
    local accent=Instance.new('Frame',card); accent.BorderSizePixel=0; accent.BackgroundColor3=Color3.fromRGB(42,201,190); accent.Size=UDim2.new(0,4,1,-28); accent.Position=UDim2.new(0,0,0,14)
    local accentCorner=Instance.new('UICorner',accent); accentCorner.CornerRadius=UDim.new(1,0)
    local function label(y,h,text,size,color)
        local l=Instance.new('TextLabel',card); l.BackgroundTransparency=1; l.Position=UDim2.new(0,16,0,y); l.Size=UDim2.new(1,-32,0,h); l.Text=text; l.TextSize=size; l.TextColor3=color; l.Font=Enum.Font.Gotham; l.TextXAlignment=Enum.TextXAlignment.Left; l.TextTruncate=Enum.TextTruncate.AtEnd; return l
    end
    local light=Color3.fromRGB(233,240,250); local muted=Color3.fromRGB(154,173,196)
    local eyebrow=label(13,16,'FIELD TOOLS     /     STARTUP',10,Color3.fromRGB(80,220,204)); eyebrow.Font=Enum.Font.GothamBold
    local title=label(31,29,'DeX  /  Explorer',22,light); title.Font=Enum.Font.GothamBold
    local status=label(62,20,initial,13,light)
    local track=Instance.new('Frame',card); track.Position=UDim2.new(0,16,0,91); track.Size=UDim2.new(1,-32,0,6); track.BackgroundColor3=Color3.fromRGB(43,57,75); track.BorderSizePixel=0
    local trackCorner=Instance.new('UICorner',track); trackCorner.CornerRadius=UDim.new(1,0)
    local fill=Instance.new('Frame',track); fill.Size=UDim2.fromScale(0,1); fill.BackgroundColor3=Color3.fromRGB(42,201,190); fill.BorderSizePixel=0
    local fillCorner=Instance.new('UICorner',fill); fillCorner.CornerRadius=UDim.new(1,0)
    local section=Instance.new('Frame',card); section.Position=UDim2.new(0,16,0,111); section.Size=UDim2.new(1,-32,0,105); section.BackgroundColor3=Color3.fromRGB(21,31,45); section.BackgroundTransparency=.12; section.BorderSizePixel=0
    local sectionCorner=Instance.new('UICorner',section); sectionCorner.CornerRadius=UDim.new(0,10)
    local log=label(120,88,table.concat(changes,'\n'),11,muted); log.Position=UDim2.new(0,28,0,120); log.Size=UDim2.new(1,-56,0,88); log.TextYAlignment=Enum.TextYAlignment.Top; log.TextWrapped=true; log.Font=Enum.Font.Code
    label(222,14,'DEX  •  MOBILE BUILD',9,Color3.fromRGB(108,137,164))
    mount(gui)
    print('[DeX] '..initial); for _,line in ipairs(changes) do print('[DeX] '..line) end
    local closed=false
    return {Object=gui,SetProgress=function(text,n) if closed then return end; status.Text=text; fill.Size=UDim2.fromScale(math.clamp(n,0,1),1); print('[DeX] '..text) end,Close=function() if not closed then closed=true; gui:Destroy() end end}
end
return Startup

end)()
local LanguageCatalog = (function()
return {
    ["Explorer"] = {PT="Explorador", ES="Explorador"},
    ["Properties"] = {PT="Propriedades", ES="Propiedades"},
    ["Notepad"] = {PT="Editor", ES="Editor"},
    ["Console"] = {PT="Console", ES="Consola"},
    ["Save Instance"] = {PT="Salvar instância", ES="Guardar instancia"},
    ["3D Viewer"] = {PT="Visualizador 3D", ES="Visor 3D"},
    ["3D Preview"] = {PT="Prévia 3D", ES="Vista 3D"},
    ["Click part to select"] = {PT="Selecionar peça", ES="Seleccionar pieza"},
    ["Close"] = {PT="Fechar", ES="Cerrar"},
    ["Copy to Clipboard"] = {PT="Copiar", ES="Copiar"},
    ["Save to File"] = {PT="Salvar arquivo", ES="Guardar archivo"},
    ["Dump Functions"] = {PT="Funções", ES="Funciones"},
    ["Execute"] = {PT="Executar", ES="Ejecutar"},
    ["Clear"] = {PT="Limpar", ES="Limpiar"},
    ["Copy parts"] = {PT="Copiar partes", ES="Copiar partes"},
    ["Copied"] = {PT="Copiado", ES="Copiado"},
    ["Copy failed"] = {PT="Falha ao copiar", ES="Error al copiar"},
    ["Copied part"] = {PT="Parte copiada", ES="Parte copiada"},
    ["Part"] = {PT="Parte", ES="Parte"},
    ["Lines"] = {PT="Linhas", ES="Líneas"},
    ["Search"] = {PT="Pesquisar", ES="Buscar"},
    ["Search workspace"] = {PT="Pesquisar objetos", ES="Buscar objetos"},
    ["Search properties"] = {PT="Pesquisar propriedades", ES="Buscar propiedades"},
    ["Cut"] = {PT="Recortar", ES="Cortar"},
    ["Copy"] = {PT="Copiar", ES="Copiar"},
    ["Paste Into"] = {PT="Colar dentro", ES="Pegar dentro"},
    ["Duplicate"] = {PT="Duplicar", ES="Duplicar"},
    ["Delete"] = {PT="Excluir", ES="Eliminar"},
    ["Delete Children"] = {PT="Excluir filhos", ES="Eliminar hijos"},
    ["Rename"] = {PT="Renomear", ES="Renombrar"},
    ["Group"] = {PT="Agrupar", ES="Agrupar"},
    ["Ungroup"] = {PT="Desagrupar", ES="Desagrupar"},
    ["Select Children"] = {PT="Selecionar filhos", ES="Seleccionar hijos"},
    ["Jump to Parent"] = {PT="Ir ao objeto pai", ES="Ir al objeto padre"},
    ["Teleport To"] = {PT="Teleportar até", ES="Teletransportar a"},
    ["Play Tween"] = {PT="Reproduzir interpolação", ES="Reproducir interpolación"},
    ["Load Animation"] = {PT="Carregar animação", ES="Cargar animación"},
    ["Stop Animation"] = {PT="Parar animação", ES="Detener animación"},
    ["Expand All"] = {PT="Expandir tudo", ES="Expandir todo"},
    ["Collapse All"] = {PT="Recolher tudo", ES="Contraer todo"},
    ["Clear Search and Jump to"] = {PT="Limpar busca e ir até", ES="Limpiar búsqueda e ir a"},
    ["Copy Path"] = {PT="Copiar caminho", ES="Copiar ruta"},
    ["Insert Object"] = {PT="Inserir objeto", ES="Insertar objeto"},
    ["Call Function"] = {PT="Chamar função", ES="Llamar función"},
    ["Get Lua References"] = {PT="Referências Lua", ES="Referencias Lua"},
    ["View Connections"] = {PT="Ver conexões", ES="Ver conexiones"},
    ["Block From Firing"] = {PT="Bloquear disparo", ES="Bloquear activación"},
    ["Unblock"] = {PT="Desbloquear", ES="Desbloquear"},
    ["Copy Roblox API Page URL"] = {PT="Copiar URL da API Roblox", ES="Copiar URL de API Roblox"},
    ["3D Preview Object"] = {PT="Prévia 3D do objeto", ES="Vista 3D del objeto"},
    ["View Object (Right click to reset)"] = {PT="Ver objeto (clique direito para redefinir)", ES="Ver objeto (clic derecho para restablecer)"},
    ["View Script"] = {PT="Ver script", ES="Ver script"},
    ["Fire TouchTransmitter"] = {PT="Ativar TouchTransmitter", ES="Activar TouchTransmitter"},
    ["Fire ClickDetector"] = {PT="Ativar ClickDetector", ES="Activar ClickDetector"},
    ["Fire ProximityPrompt"] = {PT="Ativar ProximityPrompt", ES="Activar ProximityPrompt"},
    ["Save Script"] = {PT="Salvar script", ES="Guardar script"},
    ["Save Script Bytecode"] = {PT="Salvar bytecode", ES="Guardar bytecode"},
    ["Select Character"] = {PT="Selecionar personagem", ES="Seleccionar personaje"},
    ["View Player"] = {PT="Ver jogador", ES="Ver jugador"},
    ["Select Local Player"] = {PT="Selecionar jogador local", ES="Seleccionar jugador local"},
    ["Select All Characters"] = {PT="Selecionar todos os personagens", ES="Seleccionar todos los personajes"},
    ["Refresh Nil Instances"] = {PT="Atualizar instâncias sem pai", ES="Actualizar instancias sin padre"},
    ["Hide Nil Instances"] = {PT="Ocultar instâncias sem pai", ES="Ocultar instancias sin padre"},
    ["Edit"] = {PT="Editar", ES="Editar"},
    ["Add Attribute"] = {PT="Adicionar atributo", ES="Añadir atributo"},
    ["Name"] = {PT="Nome", ES="Nombre"},
    ["Type"] = {PT="Tipo", ES="Tipo"},
    ["Cancel"] = {PT="Cancelar", ES="Cancelar"},
    ["Save"] = {PT="Salvar", ES="Guardar"},
    ["Save As"] = {PT="Salvar como", ES="Guardar como"},
    ["Color Picker"] = {PT="Seletor de cores", ES="Selector de colores"},
    ["ColorSequence Editor"] = {PT="Editor de sequência de cores", ES="Editor de secuencia de colores"},
    ["ColorSequence Color Picker"] = {PT="Seletor de sequência de cores", ES="Selector de secuencia de colores"},
    ["NumberSequence Editor"] = {PT="Editor de sequência numérica", ES="Editor de secuencia numérica"},
    ["- Select -"] = {PT="- Selecionar -", ES="- Seleccionar -"},
    ["Basic Colors"] = {PT="Cores básicas", ES="Colores básicos"},
    ["Custom Colors (RC = Set)"] = {PT="Cores personalizadas", ES="Colores personalizados"},
    ["More Colors"] = {PT="Mais cores", ES="Más colores"},
    ["Red:"] = {PT="Vermelho:", ES="Rojo:"},
    ["Green:"] = {PT="Verde:", ES="Verde:"},
    ["Blue:"] = {PT="Azul:", ES="Azul:"},
    ["Hue:"] = {PT="Matiz:", ES="Tono:"},
    ["Sat:"] = {PT="Saturação:", ES="Saturación:"},
    ["Val:"] = {PT="Valor:", ES="Valor:"},
    ["Color"] = {PT="Cor", ES="Color"},
    ["Envelope"] = {PT="Envelope", ES="Envolvente"},
    ["Time"] = {PT="Tempo", ES="Tiempo"},
    ["Value"] = {PT="Valor", ES="Valor"},
    ["Reset"] = {PT="Redefinir", ES="Restablecer"},
    ["Objects"] = {PT="Objetos", ES="Objetos"},
    ["Window"] = {PT="Janela", ES="Ventana"},
    ["OK"] = {PT="OK", ES="OK"},
    ["Stop Viewing"] = {PT="Parar visualização", ES="Detener vista"},
    ["Exit"] = {PT="Sair", ES="Salir"},
    ["Refresh"] = {PT="Atualizar", ES="Actualizar"},
    ["Enable Auto Refresh"] = {PT="Ativar atualização automática", ES="Activar actualización automática"},
    ["Disable Auto Refresh"] = {PT="Desativar atualização automática", ES="Desactivar actualización automática"},
    ["Enable Auto Rotate"] = {PT="Ativar rotação automática", ES="Activar rotación automática"},
    ["Disable Auto Rotate"] = {PT="Desativar rotação automática", ES="Desactivar rotación automática"},
    ["Lock Camera"] = {PT="Bloquear câmera", ES="Bloquear cámara"},
    ["Unlock Camera"] = {PT="Desbloquear câmera", ES="Desbloquear cámara"},
    ["Zoom In"] = {PT="Aproximar", ES="Acercar"},
    ["Zoom Out"] = {PT="Afastar", ES="Alejar"},
    ["Failed to view model: No PrimaryPart is found."] = {PT="Falha ao visualizar: PrimaryPart ausente.", ES="No se pudo visualizar: falta PrimaryPart."},
    ["Save Instance - Error"] = {PT="Salvar instância - erro", ES="Guardar instancia - error"},
    ["Save Instance - Saving"] = {PT="Salvando instância", ES="Guardando instancia"},
    ["Save Instance - Saved"] = {PT="Instância salva", ES="Instancia guardada"},
    ["Decompile Scripts (LocalScript and ModuleScript)"] = {PT="Descompilar scripts (LocalScript e ModuleScript)", ES="Descompilar scripts (LocalScript y ModuleScript)"},
    ["Decompile Timeout (s)"] = {PT="Tempo limite da descompilação (s)", ES="Tiempo límite de descompilación (s)"},
    ["Decompiler Max Threads"] = {PT="Máximo de tarefas do descompilador", ES="Máximo de tareas del descompilador"},
    ["Decompile Ignore"] = {PT="Ignorar na descompilação", ES="Ignorar en descompilación"},
    ["Save Nil Instances"] = {PT="Salvar instâncias sem pai", ES="Guardar instancias sin padre"},
    ["Remove Player Characters"] = {PT="Remover personagens dos jogadores", ES="Quitar personajes de jugadores"},
    ["Save Player Instance"] = {PT="Salvar instância do jogador", ES="Guardar instancia del jugador"},
    ["Isolate StarterPlayer"] = {PT="Isolar StarterPlayer", ES="Aislar StarterPlayer"},
    ["Ignore Default Properties"] = {PT="Ignorar propriedades padrão", ES="Ignorar propiedades predeterminadas"},
    ["Show Status"] = {PT="Exibir estado", ES="Mostrar estado"},
    ["[Setting: ON]"] = {PT="[Configuração: ON]", ES="[Ajuste: ON]"},
    ["[Setting: OFF]"] = {PT="[Configuração: OFF]", ES="[Ajuste: OFF]"},
    ["[SETTING: OFF]"] = {PT="[Configuração: OFF]", ES="[Ajuste: OFF]"},
    ["Source unavailable"] = {PT="Código indisponível", ES="Código no disponible"},
    ["SIRE ready"] = {PT="SIRE pronto", ES="SIRE listo"},
    ["SIRE: analyzing source..."] = {PT="SIRE: analisando código...", ES="SIRE: analizando código..."},
    ["SIRE: original preserved"] = {PT="SIRE: original preservado", ES="SIRE: original conservado"},
    ["verified token edits"] = {PT="alterações verificadas", ES="cambios verificados"},
    ["Attributes"] = {PT="Atributos", ES="Atributos"},
    ["Appearance"] = {PT="Aparência", ES="Apariencia"},
    ["Data"] = {PT="Dados", ES="Datos"},
    ["Behavior"] = {PT="Comportamento", ES="Comportamiento"},
    ["Transform"] = {PT="Transformação", ES="Transformación"},
    ["Physics"] = {PT="Física", ES="Física"},
    ["Collision"] = {PT="Colisão", ES="Colisión"},
    ["Rendering"] = {PT="Renderização", ES="Renderizado"},
    ["Animation"] = {PT="Animação", ES="Animación"},
    ["Localization"] = {PT="Localização", ES="Localización"},
    ["Camera"] = {PT="Câmera", ES="Cámara"},
    ["Input"] = {PT="Entrada", ES="Entrada"},
    ["Text"] = {PT="Texto", ES="Texto"},
    ["Layout"] = {PT="Layout", ES="Diseño"},
    ["Image"] = {PT="Imagem", ES="Imagen"},
    ["Sound"] = {PT="Som", ES="Sonido"},
    ["Surface"] = {PT="Superfície", ES="Superficie"},
}

end)()
local ObjectVocabulary = (function()
return {
    ["part"] = {PT="peça", ES="pieza"},
    ["base"] = {PT="base", ES="base"},
    ["mesh"] = {PT="malha", ES="malla"},
    ["union"] = {PT="união", ES="unión"},
    ["operation"] = {PT="operação", ES="operación"},
    ["folder"] = {PT="pasta", ES="carpeta"},
    ["model"] = {PT="modelo", ES="modelo"},
    ["script"] = {PT="script", ES="script"},
    ["local"] = {PT="local", ES="local"},
    ["module"] = {PT="módulo", ES="módulo"},
    ["screen"] = {PT="tela", ES="pantalla"},
    ["gui"] = {PT="GUI", ES="GUI"},
    ["frame"] = {PT="quadro", ES="marco"},
    ["button"] = {PT="botão", ES="botón"},
    ["text"] = {PT="texto", ES="texto"},
    ["label"] = {PT="rótulo", ES="etiqueta"},
    ["image"] = {PT="imagem", ES="imagen"},
    ["scrolling"] = {PT="rolagem", ES="desplazamiento"},
    ["value"] = {PT="valor", ES="valor"},
    ["string"] = {PT="texto", ES="texto"},
    ["number"] = {PT="número", ES="número"},
    ["bool"] = {PT="booleano", ES="booleano"},
    ["object"] = {PT="objeto", ES="objeto"},
    ["player"] = {PT="jogador", ES="jugador"},
    ["character"] = {PT="personagem", ES="personaje"},
    ["humanoid"] = {PT="humanoide", ES="humanoide"},
    ["root"] = {PT="raiz", ES="raíz"},
    ["head"] = {PT="cabeça", ES="cabeza"},
    ["body"] = {PT="corpo", ES="cuerpo"},
    ["left"] = {PT="esquerda", ES="izquierda"},
    ["right"] = {PT="direita", ES="derecha"},
    ["arm"] = {PT="braço", ES="brazo"},
    ["leg"] = {PT="perna", ES="pierna"},
    ["hand"] = {PT="mão", ES="mano"},
    ["foot"] = {PT="pé", ES="pie"},
    ["upper"] = {PT="superior", ES="superior"},
    ["lower"] = {PT="inferior", ES="inferior"},
    ["torso"] = {PT="torso", ES="torso"},
    ["camera"] = {PT="câmera", ES="cámara"},
    ["light"] = {PT="luz", ES="luz"},
    ["point"] = {PT="ponto", ES="punto"},
    ["spot"] = {PT="foco", ES="foco"},
    ["surface"] = {PT="superfície", ES="superficie"},
    ["sound"] = {PT="som", ES="sonido"},
    ["effect"] = {PT="efeito", ES="efecto"},
    ["particle"] = {PT="partícula", ES="partícula"},
    ["emitter"] = {PT="emissor", ES="emisor"},
    ["attachment"] = {PT="anexo", ES="accesorio"},
    ["constraint"] = {PT="restrição", ES="restricción"},
    ["weld"] = {PT="solda", ES="soldadura"},
    ["motor"] = {PT="motor", ES="motor"},
    ["door"] = {PT="porta", ES="puerta"},
    ["window"] = {PT="janela", ES="ventana"},
    ["wall"] = {PT="parede", ES="pared"},
    ["floor"] = {PT="piso", ES="suelo"},
    ["roof"] = {PT="telhado", ES="techo"},
    ["house"] = {PT="casa", ES="casa"},
    ["room"] = {PT="sala", ES="habitación"},
    ["spawn"] = {PT="nascimento", ES="aparición"},
    ["location"] = {PT="localização", ES="ubicación"},
    ["checkpoint"] = {PT="checkpoint", ES="punto de control"},
    ["inventory"] = {PT="inventário", ES="inventario"},
    ["weapon"] = {PT="arma", ES="arma"},
    ["tool"] = {PT="ferramenta", ES="herramienta"},
    ["shop"] = {PT="loja", ES="tienda"},
    ["menu"] = {PT="menu", ES="menú"},
    ["settings"] = {PT="configurações", ES="ajustes"},
    ["health"] = {PT="saúde", ES="salud"},
    ["speed"] = {PT="velocidade", ES="velocidad"},
    ["walk"] = {PT="caminhada", ES="caminar"},
    ["jump"] = {PT="salto", ES="salto"},
    ["power"] = {PT="potência", ES="potencia"},
    ["damage"] = {PT="dano", ES="daño"},
    ["position"] = {PT="posição", ES="posición"},
    ["rotation"] = {PT="rotação", ES="rotación"},
    ["size"] = {PT="tamanho", ES="tamaño"},
    ["color"] = {PT="cor", ES="color"},
    ["transparency"] = {PT="transparência", ES="transparencia"},
    ["anchored"] = {PT="ancorado", ES="anclado"},
    ["can"] = {PT="pode", ES="puede"},
    ["collide"] = {PT="colidir", ES="colisionar"},
    ["collision"] = {PT="colisão", ES="colisión"},
    ["group"] = {PT="grupo", ES="grupo"},
    ["visible"] = {PT="visível", ES="visible"},
    ["active"] = {PT="ativo", ES="activo"},
    ["enabled"] = {PT="ativado", ES="activado"},
    ["disabled"] = {PT="desativado", ES="desactivado"},
    ["parent"] = {PT="pai", ES="padre"},
    ["name"] = {PT="nome", ES="nombre"},
    ["class"] = {PT="classe", ES="clase"},
    ["id"] = {PT="ID", ES="ID"},
    ["material"] = {PT="material", ES="material"},
    ["mass"] = {PT="massa", ES="masa"},
    ["less"] = {PT="menor", ES="menor"},
    ["cast"] = {PT="projetar", ES="proyectar"},
    ["shadow"] = {PT="sombra", ES="sombra"},
    ["reflectance"] = {PT="refletância", ES="reflectancia"},
    ["orientation"] = {PT="orientação", ES="orientación"},
    ["velocity"] = {PT="velocidade", ES="velocidad"},
    ["linear"] = {PT="linear", ES="lineal"},
    ["angular"] = {PT="angular", ES="angular"},
    ["assembly"] = {PT="conjunto", ES="conjunto"},
    ["network"] = {PT="rede", ES="red"},
    ["owner"] = {PT="proprietário", ES="propietario"},
    ["attribute"] = {PT="atributo", ES="atributo"},
    ["controller"] = {PT="controlador", ES="controlador"},
    ["editor"] = {PT="editor", ES="editor"},
    ["code"] = {PT="código", ES="código"},
    ["responsive"] = {PT="responsivo", ES="adaptable"},
    ["scale"] = {PT="escala", ES="escala"},
    ["layout"] = {PT="layout", ES="diseño"},
    ["contain"] = {PT="conteúdo", ES="contenido"},
    ["lines"] = {PT="linhas", ES="líneas"},
    ["clear"] = {PT="limpar", ES="limpiar"},
    ["execute"] = {PT="executar", ES="ejecutar"},
    ["tab"] = {PT="aba", ES="pestaña"},
    ["list"] = {PT="lista", ES="lista"},
    ["main"] = {PT="principal", ES="principal"},
    ["background"] = {PT="fundo", ES="fondo"},
    ["border"] = {PT="borda", ES="borde"},
    ["font"] = {PT="fonte", ES="fuente"},
    ["alignment"] = {PT="alinhamento", ES="alineación"},
    ["anchor"] = {PT="âncora", ES="ancla"},
    ["automatic"] = {PT="automático", ES="automático"},
    ["reset"] = {PT="redefinir", ES="restablecer"},
    ["order"] = {PT="ordem", ES="orden"},
    ["index"] = {PT="índice", ES="índice"},
    ["priority"] = {PT="prioridade", ES="prioridad"},
    ["team"] = {PT="equipe", ES="equipo"},
    ["remote"] = {PT="remoto", ES="remoto"},
    ["event"] = {PT="evento", ES="evento"},
    ["function"] = {PT="função", ES="función"},
    ["animation"] = {PT="animação", ES="animación"},
    ["track"] = {PT="trilha", ES="pista"},
    ["terrain"] = {PT="terreno", ES="terreno"},
    ["water"] = {PT="água", ES="agua"},
    ["fire"] = {PT="fogo", ES="fuego"},
    ["smoke"] = {PT="fumaça", ES="humo"},
    ["beam"] = {PT="feixe", ES="haz"},
    ["trail"] = {PT="rastro", ES="rastro"},
}

end)()
local MobileLanguage = (function()
-- Label and display-name localization; never mutates actual Instance.Name or API keys.
local LanguageCatalog=LanguageCatalog or require("./LanguageCatalog")
local ObjectVocabulary=ObjectVocabulary or require("./ObjectVocabulary")
local Language={}
function Language.translate(lang,key)
    local entry=LanguageCatalog[key]
    return (entry and entry[lang]) or key
end
function Language.has(key) return LanguageCatalog[key]~=nil end
function Language.next(lang) return lang=='EN' and 'PT' or lang=='PT' and 'ES' or 'EN' end
function Language.displayName(lang,name,preserve)
    if preserve or lang=='EN' or type(name)~='string' then return name end
    if #name>120 or name:find('[^%w_ %-]') then return name end
    local separated=name:gsub('(%u)(%u%l)','%1 %2'):gsub('(%l)(%u)','%1 %2'):gsub('(%a)(%d)','%1 %2'):gsub('[_%-]',' ')
    local words,changed={},false
    for word in separated:gmatch('%S+') do
        local entry=ObjectVocabulary[word:lower()]
        if entry and entry[lang] then
            words[#words+1]=entry[lang]; changed=true
        elseif word:match('^%d+$') then words[#words+1]=word
        else return name end -- preserve proper names and unknown identifiers
    end
    return changed and table.concat(words,' ') or name
end
return Language

end)()

local oldgame = oldgame or game

cloneref = cloneref or function(ref)
	if not getreg then return ref end
	
	local InstanceList
	
	local a = Instance.new("Part")
	for _, c in pairs(getreg()) do
		if type(c) == "table" and #c then
			if rawget(c, "__mode") == "kvs" then
				for d, e in pairs(c) do
					if e == a then
						InstanceList = c
						break
					end
				end
			end
		end
	end
	local f = {}
	function f.invalidate(g)
		if not InstanceList then
			return
		end
		for b, c in pairs(InstanceList) do
			if c == g then
				InstanceList[b] = nil
				return g
			end
		end
	end
	return f.invalidate
end

local isFsSupported = readfile and writefile and isfile and isfolder and listfiles and delfile and delfolder

-- Main vars
local Main, Explorer, Properties, ScriptViewer, Console, SaveInstance, ModelViewer--[[, SecretServicePanel]], DefaultSettings, Notebook, Serializer, Lib local ggv = getgenv or nil
local API, RMD

-- Default Settings
DefaultSettings = (function()
	local rgb = Color3.fromRGB	
	
	return {
		Explorer = {
			_Recurse = true,
			Sorting = true,
			TeleportToOffset = Vector3.new(0,0,0),
			ClickToRename = true,
			AutoUpdateSearch = true,
			AutoUpdateMode = 0, -- 0 Default, 1 no tree update, 2 no descendant events, 3 frozen
			PartSelectionBox = true,
			GuiSelectionBox = true,
			CopyPathUseGetChildren = true
		},
		Properties = {
			_Recurse = true,
			MaxConflictCheck = 50,
			ShowDeprecated = true,
			ShowHidden = false,
			ClearOnFocus = false,
			LoadstringInput = true,
			NumberRounding = 3,
			ShowAttributes = true,
			MaxAttributes = 50,
			ScaleType = 0 -- 0 Full Name Shown, 1 Equal Halves
		},
		Theme = {
			_Recurse = true,
			Main1 = rgb(52,52,52),
			Main2 = rgb(45,45,45),
			Outline1 = rgb(33,33,33), -- Mainly frames
			Outline2 = rgb(55,55,55), -- Mainly button
			Outline3 = rgb(30,30,30), -- Mainly textbox
			TextBox = rgb(38,38,38),
			Menu = rgb(32,32,32),
			ListSelection = rgb(11,90,175),
			Button = rgb(60,60,60),
			ButtonHover = rgb(68,68,68),
			ButtonPress = rgb(40,40,40),
			Highlight = rgb(75,75,75),
			Text = rgb(255,255,255),
			PlaceholderText = rgb(100,100,100),
			Important = rgb(255,0,0),
			ExplorerIconMap = "",
			MiscIconMap = "",
			Syntax = {
				Text = rgb(204,204,204),
				Background = rgb(36,36,36),
				Selection = rgb(255,255,255),
				SelectionBack = rgb(11,90,175),
				Operator = rgb(204,204,204),
				Number = rgb(255,198,0),
				String = rgb(173,241,149),
				Comment = rgb(102,102,102),
				Keyword = rgb(248,109,124),
				Error = rgb(255,0,0),
				FindBackground = rgb(141,118,0),
				MatchingWord = rgb(85,85,85),
				BuiltIn = rgb(132,214,247),
				CurrentLine = rgb(45,50,65),
				LocalMethod = rgb(253,251,172),
				LocalProperty = rgb(97,161,241),
				Nil = rgb(255,198,0),
				Bool = rgb(255,198,0),
				Function = rgb(248,109,124),
				Local = rgb(248,109,124),
				Self = rgb(248,109,124),
				FunctionName = rgb(253,251,172),
				Bracket = rgb(204,204,204)
			},
		},
		Window = {
			TitleOnMiddle = false,
			Transparency = .2
		},
		RemoteBlockWriteAttribute = false, -- writes attribute to remote instance if remote is blocked/unblocked
		ClassIcon = "NewDark",
		-- What available icons:
		-- > Vanilla3
		-- > Old
		-- > NewDark
	}
end)()

-- Vars
local Settings = DefaultSettings or {}
local Apps = {}
local env = {}

local service = setmetatable({},{__index = function(self,name)
	local serv = cloneref(game:GetService(name))
	self[name] = serv
	return serv
end})
local plr = service.Players.LocalPlayer or service.Players.PlayerAdded:wait()

local create = function(data)
	local insts = {}
	for i,v in pairs(data) do insts[v[1]] = Instance.new(v[2]) end

	for _,v in pairs(data) do
		for prop,val in pairs(v[3]) do
			if type(val) == "table" then
				insts[v[1]][prop] = insts[val[1]]
			else
				insts[v[1]][prop] = val
				if Main and Main.BindUIProperty and type(val)=="string" and (prop=="PlaceholderText" or (prop=="Text" and Main.IsFixedCaption(val))) then
					Main.BindUIProperty(insts[v[1]],prop,val)
				end
			end
		end
	end

	return insts[1]
end

local createSimple = function(class,props)
	local inst = Instance.new(class)
	for i,v in next,props do
		inst[i] = v
	end
	return inst
end

Main = (function()
	local Main = {}

	Main.ModuleList = {"Explorer","Properties","ScriptViewer","Console","SaveInstance","ModelViewer"}
	Main.Elevated = false
	Main.AllowDraggableOnMobile = true
	Main.MissingEnv = {}
	Main.Version = "2.2 + SIRE Mobile 1.4"
	Main.Mouse = plr:GetMouse()
	Main.AppControls = {}
	Main.Apps = Apps
	Main.MenuApps = {}
	Main.GitRepoName = "AZYsGithub/DexPlusPlus"

	Main.DisplayOrders = {
		SideWindow = 8,
		Window = 10,
		Menu = 100000,
		Core = 101000
	}
	
	--[[Main.LoadAdonisBypass = function()
		-- skidded off reddit :pensive:
		local getinfo = getinfo or debug.getinfo
		local DEBUG = false
		local Hooked = {}

		local Detected, Kill

		setthreadidentity(2)

		for i, v in getgc(true) do
			if typeof(v) == "table" then
				local DetectFunc = rawget(v, "Detected")
				local KillFunc = rawget(v, "Kill")

				if typeof(DetectFunc) == "function" and not Detected then
					Detected = DetectFunc

					local Old; Old = hookfunction(Detected, function(Action, Info, NoCrash)
						if Action ~= "_" then
							if DEBUG then
								warn(`Adonis AntiCheat flagged\nMethod: {Action}\nInfo: {Info}`)
							end
						end

						return true
					end)

					table.insert(Hooked, Detected)
				end

				if rawget(v, "Variables") and rawget(v, "Process") and typeof(KillFunc) == "function" and not Kill then
					Kill = KillFunc
					local Old; Old = hookfunction(Kill, function(Info)
						if DEBUG then
							warn(`Adonis AntiCheat tried to kill (fallback): {Info}`)
						end
					end)

					table.insert(Hooked, Kill)
				end
			end
		end

		local Old; Old = hookfunction(getrenv().debug.info, newcclosure(function(...)
			local LevelOrFunc, Info = ...

			if Detected and LevelOrFunc == Detected then
				if DEBUG then
					warn(`Adonis AntiCheat sanity check detected and broken`)
				end

				return coroutine.yield(coroutine.running())
			end

			return Old(...)
		end))
		-- setthreadidentity(9)
		setthreadidentity(7)
	end
	
	Main.LoadGCBypass = function()
		loadstring(game:HttpGet("https://raw.githubusercontent.com/secretisadev/Babyhamsta_Backup/refs/heads/main/Universal/Bypasses.lua", true))()
	end]]
	
	Main.GetRandomString = function()
		local output = ""
		for i = 2, 25 do
			output = output .. string.char(math.random(1,250))
		end
		
		return output
	end
	
	Main.SecureGui = function(gui)
		--warn("Secured: "..gui.Name)
		gui.Name = Main.GetRandomString()
		-- service already using cloneref
		if gethui then
			gui.Parent = gethui()
		elseif syn and syn.protect_gui then
			syn.protect_gui(gui)
			gui.Parent = service.CoreGui
		elseif protect_gui then
			protect_gui(gui)
			gui.Parent = service.CoreGui
		elseif protectgui then
			protectgui(gui)
			gui.Parent = service.CoreGui
		else
			if Main.Elevated then
				gui.Parent = service.CoreGui
			else
				gui.Parent = service.Players.LocalPlayer:WaitForChild("PlayerGui")
			end
		end
	end

	Main.GetInitDeps = function()
		return {
			Main = Main,
			Lib = Lib,
			Apps = Apps,
			Settings = Settings,

			API = API,
			RMD = RMD,
			env = env,
			service = service,
			plr = plr,
			create = create,
			createSimple = createSimple
		}
	end

	Main.Error = function(str)
		if rconsoleprint then
			rconsoleprint("DEX ERROR: "..tostring(str).."\n")
			wait(9e9)
		else
			error(str)
		end
	end

	Main.LoadModule = function(name)
		if Main.Elevated then -- If you don't have filesystem api then ur outta luck tbh
			local control

			if EmbeddedModules then -- Offline Modules
				control = EmbeddedModules[name]()

				-- TODO: Remove when open source
				if gethsfuncs then
					control = _G.moduleData
				end

				if not control then Main.Error("Missing Embedded Module: "..name) end
			elseif _G.DebugLoadModel then -- Load Debug Model File
				local model = Main.DebugModel
				if not model then model = oldgame:GetObjects(getsynasset("AfterModules.rbxm"))[1] end

				control = loadstring(model.Modules[name].Source)()
				print("Locally Loaded Module",name,control)
			else
				-- Get hash data
				local hashs = Main.ModuleHashData
				if not hashs then
					local s,hashDataStr = pcall(oldgame.HttpGet, game, "https://api.github.com/repos/"..Main.GitRepoName.."/ModuleHashs.dat")
					if not s then Main.Error("Failed to get module hashs") end

					local s,hashData = pcall(service.HttpService.JSONDecode,service.HttpService,hashDataStr)
					if not s then Main.Error("Failed to decode module hash JSON") end

					hashs = hashData
					Main.ModuleHashData = hashs
				end

				-- Check if local copy exists with matching hashs
				local hashfunc = (syn and syn.crypt.hash) or function() return "" end
				local filePath = "dex/ModuleCache/"..name..".lua"
				local s,moduleStr = pcall(env.readfile,filePath)

				if s and hashfunc(moduleStr) == hashs[name] then
					control = loadstring(moduleStr)()
				else
					-- Download and cache
					local s,moduleStr = pcall(oldgame.HttpGet, game, "https://api.github.com/repos/"..Main.GitRepoName.."/Modules/"..name..".lua")
					if not s then Main.Error("Failed to get external module data of "..name) end

					env.writefile(filePath,moduleStr)
					control = loadstring(moduleStr)()
				end
			end

			Main.AppControls[name] = control
			control.InitDeps(Main.GetInitDeps())

			local moduleData = control.Main()
			Apps[name] = moduleData
			return moduleData
		else
			local module = script:WaitForChild("Modules"):WaitForChild(name,2)
			if not module then Main.Error("CANNOT FIND MODULE "..name) end

			local control = require(module)
			Main.AppControls[name] = control
			control.InitDeps(Main.GetInitDeps())

			local moduleData = control.Main()
			Apps[name] = moduleData
			return moduleData
		end
	end

	Main.LoadModules = function()
		for i,v in pairs(Main.ModuleList) do
			local s,e = pcall(Main.LoadModule,v)
			if not s then
				Main.Error("FAILED LOADING " .. v .. " CAUSE " .. e)
			end
		end

		-- Init Major Apps and define them in modules
		Explorer = Apps.Explorer
		Properties = Apps.Properties
		ScriptViewer = Apps.ScriptViewer
		Console = Apps.Console
		SaveInstance = Apps.SaveInstance
		ModelViewer = Apps.ModelViewer
		Notebook = Apps.Notebook
		
		--SecretServicePanel = Apps.SecretServicePanel
		local appTable = {
			Explorer = Explorer,
			Properties = Properties,
			ScriptViewer = ScriptViewer,
			Console = Console,
			SaveInstance = SaveInstance,
			ModelViewer = ModelViewer,
			Notebook = Notebook,
			
			--SecretServicePanel = SecretServicePanel,
		}

		Main.AppControls.Lib.InitAfterMain(appTable)
		for i,v in pairs(Main.ModuleList) do
			local control = Main.AppControls[v]
			if control then
				control.InitAfterMain(appTable)
			end
		end
	end

	Main.InitEnv = function()
		setmetatable(env,{__newindex = function(self,name,func)
			if not func then Main.MissingEnv[#Main.MissingEnv+1] = name return end
			rawset(self,name,func)
		end})

		env.isonmobile = game:GetService("UserInputService").TouchEnabled
		
		env.loadstring = (pcall(loadstring,"local a = 1") and loadstring) or (game:GetService("RunService"):IsStudio() and script.Modules:FindFirstChild("Loadstring") and require(script.Modules:FindFirstChild("Loadstring")))

		-- file
		env.isfile = isfile
		env.isfolder = isfolder
		env.readfile = readfile
		env.writefile = writefile
		env.appendfile = appendfile
		env.makefolder = makefolder
		env.listfiles = listfiles
		env.loadfile = loadfile
		env.saveinstance = saveinstance or (function()
			--warn("No built-in saveinstance exists, using SynSaveInstance and wrapper...")
			if game:GetService("RunService"):IsStudio() then return function() error("Cannot run in Roblox Studio!") end end
			local Params = {
				RepoURL = "https://raw.githubusercontent.com/luau/SynSaveInstance/main/",
				SSI = "saveinstance",
			}
			local synsaveinstance = loadstring(oldgame:HttpGet(Params.RepoURL .. Params.SSI .. ".luau", true), Params.SSI)()
		
			local function wrappedsaveinstance(obj, filepath, options)
				options["FilePath"] = filepath
				--options["ReadMe"] = false
				options["Object"] = obj
				return synsaveinstance(options)
			end
			
			getgenv().saveinstance = wrappedsaveinstance
			return wrappedsaveinstance
		end)()
		
		env.parsefile = function(name)
			return tostring(name):gsub("[*\\?:<>|]+", ""):sub(1, 175)
		end

		-- debug
		env.getupvalues = debug.getupvalues or getupvalues or getupvals
		env.getconstants = debug.getconstants or getconstants or getconsts
		env.islclosure = islclosure or is_l_closure
		env.checkcaller = checkcaller
		env.getreg = getreg
		env.getgc = getgc
		
		-- hooks
		env.hookfunction = hookfunction
		env.hookmetamethod = hookmetamethod

		-- other
		env.getscriptbytecode = getscriptbytecode
		env.setfflag = setfflag
		env.protectgui = protect_gui or (syn and syn.protect_gui)
		env.gethui = gethui
		env.setclipboard = setclipboard
		env.getnilinstances = getnilinstances or get_nil_instances
		env.getloadedmodules = getloadedmodules
		
		env.isViableDecompileScript = function(obj)
			if obj:IsA("ModuleScript") then
				return true
			elseif obj:IsA("LocalScript") and (obj.RunContext == Enum.RunContext.Client or obj.RunContext == Enum.RunContext.Legacy) then
				return true
			elseif obj:IsA("Script") and obj.RunContext == Enum.RunContext.Client then
				return true
			end
			return false
		end
		env.request = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request
		
		env.decompile = decompile or (function()
			-- by lovrewe
			--warn("No built-in decompiler exists, using Konstant decompiler...")
			--assert(getscriptbytecode, "Exploit not supported.")
			
			if not env.getscriptbytecode then --[[warn('Konstant decompiler is not supported. "getscriptbytecode" is missing.')]] return end

			local API = "http://api.plusgiant5.com"

			local last_call = 0

			local request = env.request

			local function call(konstantType, scriptPath)
				local success, bytecode = pcall(env.getscriptbytecode, scriptPath)

				if (not success) then
					return `-- Failed to get script bytecode, error:\n\n--[[\n{bytecode}\n--]]`
				end

				local time_elapsed = os.clock() - last_call
				if time_elapsed <= .5 then
					task.wait(.5 - time_elapsed)
				end

				local httpResult = request({
					Url = API .. konstantType,
					Body = bytecode,
					Method = "POST",
					Headers = {
						["Content-Type"] = "text/plain"
					}
				})

				last_call = os.clock()

				if (httpResult.StatusCode ~= 200) then
					return `-- Error occurred while requesting Konstant API, error:\n\n--[[\n{httpResult.Body}\n--]]`
				else
					return httpResult.Body
				end
			end

			local function decompile(scriptPath)
				return call("/konstant/decompile", scriptPath)
			end

			getgenv().decompile = decompile
			
			env.decompile = decompile
			return decompile
		end)()

		if identifyexecutor then
			Main.Executor = identifyexecutor()
		end

		Main.GuiHolder = Main.Elevated and service.CoreGui or plr:FindFirstChildOfClass("PlayerGui")

		setmetatable(env,nil)
	end

	Main.IncompatibleTest = function()
		--[[local function incompatibleMessage(reason, tolerated)
			local msg = Instance.new("ScreenGui")
			msg.IgnoreGuiInset = true
			local t = Instance.new("TextLabel",msg)
			t.BackgroundColor3 = Color3.fromRGB(50,50,50)
			t.Position = UDim2.new(0,0,0,0)
			t.Size = UDim2.new(1,0,1,0)
			t.TextColor3 = Color3.new(1,1,1)
			t.TextWrapped = true
			t.TextScaled = true
			t.Text = "\n\n\n\n\n\n\n\nHello Skidsploit user,\nZinnia, Chillz and the Secret Service does not approve of Dex being used on your skidsploit.\nPlease consider getting something better.\n\nIncompatible Reason: "..reason.."\n\n\n\n\n\n\n\n"
			
			-- This sound wont work!!!
			local sound = Instance.new("Sound",msg)
			sound.SoundId = "rbxassetid://175964948"
			sound.Volume = 1
			sound.Looped = true
			sound.Playing = true
			
			if not tolerated then
				Lib.ShowGui(msg)
				
				if os and os.execute then pcall(os.execute,'explorer "https://weao.xyz"') end
				if pcall(game.GetService, game,"MessageBusService") and game:GetService("MessageBusService").Publish then pcall(game:GetService("MessageBusService").Publish, game:GetService("MessageBusService"), game:GetService("MessageBusService"):GetMessageId("Linking", "openURLRequest"), {url = 'explorer "https://weao.xyz"'}) end
			else
				warn(msg)
			end			
		end
		
																																													local yummy, evilList = "\105\100\101\110\116\105\102\121\101\120\101\99\117\116\111\114", { "\120\101\110\111", "\115\111\108\97\114\97", "\119\97\118\101" }
																																													if ggv and ggv()[yummy] then local wow = ggv()[yummy] if table.find(evilList, string.lower(wow)) then incompatibleMessage("\83\72\73\84\84\89\32\69\88\69\67\85\84\79\82") end end
																																													
		local t = {}
		t[1] = t
		local x = unpack(t) or incompatibleMessage("WRAPPER FAILED TO CYCLIC #1")
		if x[1] ~= t then incompatibleMessage("WRAPPER FAILED TO CYCLIC #2") end
		
		if game ~= workspace.Parent then
			incompatibleMessage("WRAPPER NO CACHE (game ≠ workspace.Parent)", true)
			game = workspace.Parent
		end
		
		if Main.Elevated and not loadstring("for i = 1,1 do continue end") then incompatibleMessage("CAN'T CONTINUE OR NO LOADSTRING")end
		
		local obj = newproxy(true)
		local mt = getmetatable(obj)
		mt.__index = function() incompatibleMessage("CAN'T NAMECALL (__index triggered instead of __namecall)") end
		mt.__namecall = function() end
		obj:No()
		
		local fEnv = setmetatable({zin = 5},{__index = getfenv()})
		local caller = function(f) f() end
		setfenv(caller,fEnv)
		caller(function() if not getfenv(2).zin then incompatibleMessage("RERU WILL BE FILING A LAWSUIT AGAINST YOU SOON") end end)
		
		local second = false
		coroutine.wrap(function() local start = tick() wait(5) if tick() - start < 0.1 or not second then incompatibleMessage("SKIDDED YIELDING") end end)()
		second = true]]
	end
	
	local function serialize(val)
		if typeof(val) == "Color3" then
			local serializedColor = {}
			serializedColor.R = val.R
			serializedColor.G = val.G
			serializedColor.B = val.B
			return serializedColor
		else
			return val
		end
	end
	
	local function deserialize(val)
		if typeof(val) == "table" then
			if val.R and val.G and val.B then
				return Color3.new(val.R, val.G, val.B)
			else
				return val
			end
		else
			return val
		end
	end
	
	Main.ExportSettings = function()
		local rawData = Settings or DefaultSettings

		local function recur(tbl)
			local newTbl = {}
			for i, v in pairs(tbl) do
				if typeof(v) == "table" then
					newTbl[i] = recur(v)
				else
					newTbl[i] = serialize(v)
				end
			end
			return newTbl
		end

		-- serialize color3 sebelum encode
		local serializedData = recur(rawData)

		local s, json = pcall(service.HttpService.JSONEncode, service.HttpService, serializedData)
		if s and json then
			return json
		end
	end


	--warn(Main.ExportSettings())

	Main.LoadSettings = function()
		local s, data = pcall(env.readfile or error, "DexSettings.json")
		if s and data and data ~= "" then
			local s, decoded = pcall(service.HttpService.JSONDecode, service.HttpService, data)
			if s and decoded then

				local function recur(tbl)
					local newTbl = {}
					for i, v in pairs(tbl) do
						if typeof(v) == "table" then
							newTbl[i] = deserialize(recur(v))
						else
							newTbl[i] = deserialize(v)
						end
					end
					return newTbl
				end

				local deserializedData = recur(decoded)
				for k, v in pairs(deserializedData) do
					Settings[k] = v
				end

			else
				warn("failed to decode settings json")
			end
		else
			Main.ResetSettings()
		end
	end

	
	

	Main.ResetSettings = function()
		local function recur(t,res)
			for set,val in pairs(t) do
				if type(val) == "table" and val._Recurse then
					if type(res[set]) ~= "table" then
						res[set] = {}
					end
					recur(val,res[set])
				else
					res[set] = val
				end
			end
			return res
		end
		recur(DefaultSettings,Settings)
	end

	Main.FetchAPI = function(callbackiflong, callbackiftoolong, XD)
		local downloaded = false
		local api,rawAPI
		if Main.Elevated then
			if Main.LocalDepsUpToDate() then
				local localAPI = Lib.ReadFile("dex/rbx_api.dat")
				if localAPI then 
					rawAPI = localAPI
				else
					Main.DepsVersionData[1] = ""
				end
			end
			task.spawn(function()
				task.wait(10)
				if not downloaded and callbackiflong then callbackiflong() end

				task.wait(20) -- 30
				if not downloaded and callbackiftoolong then callbackiftoolong() end

				task.wait(30) -- 60
				if not downloaded and XD then XD() end
			end)
			-- lmfao async makes it work to load big file
			rawAPI = rawAPI or game:HttpGet("http://setup.roblox.com/"..Main.RobloxVersion.."-API-Dump.json")
		else
			if script:FindFirstChild("API") then
				rawAPI = require(script.API)
			else
				error("NO API EXISTS")
			end
		end
		downloaded = true
		
		Main.RawAPI = rawAPI
		api = service.HttpService:JSONDecode(rawAPI)

		local classes,enums = {},{}
		local categoryOrder,seenCategories = {},{}

		local function insertAbove(t,item,aboveItem)
			local findPos = table.find(t,item)
			if not findPos then return end
			table.remove(t,findPos)

			local pos = table.find(t,aboveItem)
			if not pos then return end
			table.insert(t,pos,item)
		end

		for _,class in pairs(api.Classes) do
			local newClass = {}
			newClass.Name = class.Name
			newClass.Superclass = class.Superclass
			newClass.Properties = {}
			newClass.Functions = {}
			newClass.Events = {}
			newClass.Callbacks = {}
			newClass.Tags = {}

			if class.Tags then for c,tag in pairs(class.Tags) do newClass.Tags[tag] = true end end
			for __,member in pairs(class.Members) do
				local newMember = {}
				newMember.Name = member.Name
				newMember.Class = class.Name
				newMember.Security = member.Security
				newMember.Tags ={}
				if member.Tags then for c,tag in pairs(member.Tags) do newMember.Tags[tag] = true end end

				local mType = member.MemberType
				if mType == "Property" then
					local propCategory = member.Category or "Other"
					propCategory = propCategory:match("^%s*(.-)%s*$")
					if not seenCategories[propCategory] then
						categoryOrder[#categoryOrder+1] = propCategory
						seenCategories[propCategory] = true
					end
					newMember.ValueType = member.ValueType
					newMember.Category = propCategory
					newMember.Serialization = member.Serialization
					table.insert(newClass.Properties,newMember)
				elseif mType == "Function" then
					newMember.Parameters = {}
					newMember.ReturnType = member.ReturnType.Name
					for c,param in pairs(member.Parameters) do
						table.insert(newMember.Parameters,{Name = param.Name, Type = param.Type.Name})
					end
					table.insert(newClass.Functions,newMember)
				elseif mType == "Event" then
					newMember.Parameters = {}
					for c,param in pairs(member.Parameters) do
						table.insert(newMember.Parameters,{Name = param.Name, Type = param.Type.Name})
					end
					table.insert(newClass.Events,newMember)
				end
			end

			classes[class.Name] = newClass
		end

		for _,class in pairs(classes) do
			class.Superclass = classes[class.Superclass]
		end

		for _,enum in pairs(api.Enums) do
			local newEnum = {}
			newEnum.Name = enum.Name
			newEnum.Items = {}
			newEnum.Tags = {}

			if enum.Tags then for c,tag in pairs(enum.Tags) do newEnum.Tags[tag] = true end end
			for __,item in pairs(enum.Items) do
				local newItem = {}
				newItem.Name = item.Name
				newItem.Value = item.Value
				table.insert(newEnum.Items,newItem)
			end

			enums[enum.Name] = newEnum
		end

		local function getMember(class,member)
			if not classes[class] or not classes[class][member] then return end
			local result = {}

			local currentClass = classes[class]
			while currentClass do
				for _,entry in pairs(currentClass[member]) do
					result[#result+1] = entry
				end
				currentClass = currentClass.Superclass
			end

			table.sort(result,function(a,b) return a.Name < b.Name end)
			return result
		end

		insertAbove(categoryOrder,"Behavior","Tuning")
		insertAbove(categoryOrder,"Appearance","Data")
		insertAbove(categoryOrder,"Attachments","Axes")
		insertAbove(categoryOrder,"Cylinder","Slider")
		insertAbove(categoryOrder,"Localization","Jump Settings")
		insertAbove(categoryOrder,"Surface","Motion")
		insertAbove(categoryOrder,"Surface Inputs","Surface")
		insertAbove(categoryOrder,"Part","Surface Inputs")
		insertAbove(categoryOrder,"Assembly","Surface Inputs")
		insertAbove(categoryOrder,"Character","Controls")
		categoryOrder[#categoryOrder+1] = "Unscriptable"
		categoryOrder[#categoryOrder+1] = "Attributes"

		local categoryOrderMap = {}
		for i = 1,#categoryOrder do
			categoryOrderMap[categoryOrder[i]] = i
		end

		return {
			Classes = classes,
			Enums = enums,
			CategoryOrder = categoryOrderMap,
			GetMember = getMember
		}
	end

	Main.FetchRMD = function()
		local rawXML
		if Main.Elevated then
			if Main.LocalDepsUpToDate() then
				local localRMD = Lib.ReadFile("dex/rbx_rmd.dat")
				if localRMD then 
					rawXML = localRMD
				else
					Main.DepsVersionData[1] = ""
				end
			end
			rawXML = rawXML or game:HttpGet("https://raw.githubusercontent.com/CloneTrooper1019/Roblox-Client-Tracker/roblox/ReflectionMetadata.xml")
		else
			if script:FindFirstChild("RMD") then
				rawXML = require(script.RMD)
			else
				error("NO RMD EXISTS")
			end
		end
		Main.RawRMD = rawXML
		local parsed = Lib.ParseXML(rawXML)
		local classList = parsed.children[1].children[1].children
		local enumList = parsed.children[1].children[2].children
		local propertyOrders = {}

		local classes,enums = {},{}
		for _,class in pairs(classList) do
			local className = ""
			for _,child in pairs(class.children) do
				if child.tag == "Properties" then
					local data = {Properties = {}, Functions = {}}
					local props = child.children
					for _,prop in pairs(props) do
						local name = prop.attrs.name
						name = name:sub(1,1):upper()..name:sub(2)
						data[name] = prop.children[1].text
					end
					className = data.Name
					classes[className] = data
				elseif child.attrs.class == "ReflectionMetadataProperties" then
					local members = child.children
					for _,member in pairs(members) do
						if member.attrs.class == "ReflectionMetadataMember" then
							local data = {}
							if member.children[1].tag == "Properties" then
								local props = member.children[1].children
								for _,prop in pairs(props) do
									if prop.attrs then
										local name = prop.attrs.name
										name = name:sub(1,1):upper()..name:sub(2)
										data[name] = prop.children[1].text
									end
								end
								if data.PropertyOrder then
									local orders = propertyOrders[className]
									if not orders then orders = {} propertyOrders[className] = orders end
									orders[data.Name] = tonumber(data.PropertyOrder)
								end
								classes[className].Properties[data.Name] = data
							end
						end
					end
				elseif child.attrs.class == "ReflectionMetadataFunctions" then
					local members = child.children
					for _,member in pairs(members) do
						if member.attrs.class == "ReflectionMetadataMember" then
							local data = {}
							if member.children[1].tag == "Properties" then
								local props = member.children[1].children
								for _,prop in pairs(props) do
									if prop.attrs then
										local name = prop.attrs.name
										name = name:sub(1,1):upper()..name:sub(2)
										data[name] = prop.children[1].text
									end
								end
								classes[className].Functions[data.Name] = data
							end
						end
					end
				end
			end
		end

		for _,enum in pairs(enumList) do
			local enumName = ""
			for _,child in pairs(enum.children) do
				if child.tag == "Properties" then
					local data = {Items = {}}
					local props = child.children
					for _,prop in pairs(props) do
						local name = prop.attrs.name
						name = name:sub(1,1):upper()..name:sub(2)
						data[name] = prop.children[1].text
					end
					enumName = data.Name
					enums[enumName] = data
				elseif child.attrs.class == "ReflectionMetadataEnumItem" then
					local data = {}
					if child.children[1].tag == "Properties" then
						local props = child.children[1].children
						for _,prop in pairs(props) do
							local name = prop.attrs.name
							name = name:sub(1,1):upper()..name:sub(2)
							data[name] = prop.children[1].text
						end
						enums[enumName].Items[data.Name] = data
					end
				end
			end
		end

		return {Classes = classes, Enums = enums, PropertyOrders = propertyOrders}
	end

	Main.ShowGui = Main.SecureGui

	Main.CreateIntro = function(initStatus)
		return MobileStartupCard.create(Main.ShowGui,initStatus)
	end

	local languageBindings = setmetatable({}, {__mode="k"})
	local function getLanguage()
		local lang=Settings.UILanguage
		return (lang=="PT" or lang=="ES") and lang or "EN"
	end
	Main.GetUILanguage = getLanguage
	Main.DisplayPropertyName = function(key)
		local translated=MobileLanguage.translate(getLanguage(),key)
		if translated~=key then return translated end
		return MobileLanguage.displayName(getLanguage(),key,false)
	end
	Main.DisplayObjectName = function(obj)
		local raw=tostring(obj)
		local ok,root=pcall(function() return obj.Parent==game or obj==game end)
		return MobileLanguage.displayName(getLanguage(),raw,not ok or root)
	end
	Main.UIText = function(key) return MobileLanguage.translate(getLanguage(),key) end
	Main.BindUIText = function(obj,key)
		if type(obj)=="table" then obj=obj.Gui end
		if not obj then return end
		languageBindings[obj]={key=key,prop="Text"}
		obj.Text=Main.UIText(key)
	end
	local fixedCaptions={ ["Basic Colors"]=true,["Custom Colors (RC = Set)"]=true,["More Colors"]=true,["Red:"]=true,["Green:"]=true,["Blue:"]=true,["Hue:"]=true,["Sat:"]=true,["Val:"]=true,Color=true,Envelope=true,Time=true,Value=true,Reset=true,Delete=true,OK=true, ["Add Attribute"]=true }
	Main.IsFixedCaption=function(key) return fixedCaptions[key]==true end
	Main.BindUIProperty = function(obj,prop,key)
		if not MobileLanguage.has(key) then return end
		if prop=="Text" and obj:IsA("TextBox") then return end
		languageBindings[obj]={key=key,prop=prop}
		obj[prop]=Main.UIText(key)
	end
	Main.CycleLanguage = function()
		local language=MobileLanguage.next(getLanguage())
		Settings.UILanguage=language
		for obj,b in pairs(languageBindings) do if obj.Parent then obj[b.prop]=Main.UIText(b.key) end end
		if Explorer and Explorer.Update then pcall(function() Explorer.Update(); Explorer.Refresh() end) end
		if Properties and Properties.Update then pcall(function() Properties.Update(); Properties.Refresh() end) end
		if ScriptViewer and ScriptViewer.RefreshLanguage then ScriptViewer.RefreshLanguage() end
		if env.writefile then pcall(function() env.writefile("DexSettings.json",Main.ExportSettings()) end) end
		return language
	end

	Main.CreateApp = function(data)
		if Main.MenuApps[data.Name] then return end -- TODO: Handle conflict
		local control = {}

		local app = Main.AppTemplate:Clone()

		local iconIndex = data.Icon
		if data.IconMap and iconIndex then
			if type(iconIndex) == "number" then
				data.IconMap:Display(app.Main.Icon,iconIndex)
			elseif type(iconIndex) == "string" then
				data.IconMap:DisplayByKey(app.Main.Icon,iconIndex)
			end
		elseif type(iconIndex) == "string" then
			app.Main.Icon.Image = iconIndex
		else
			app.Main.Icon.Image = ""
		end

		local function updateState()
			app.Main.BackgroundTransparency = data.Open and 0 or (Lib.CheckMouseInGui(app.Main) and 0 or 1)
			app.Main.Highlight.Visible = data.Open
		end

		local function enable(silent)
			if data.Open then return end
			data.Open = true
			updateState()
			if not silent then
				if data.Window then data.Window:Show() end
				if data.OnClick then data.OnClick(data.Open) end
			end
		end

		local function disable(silent)
			if not data.Open then return end
			data.Open = false
			updateState()
			if not silent then
				if data.Window then data.Window:Hide() end
				if data.OnClick then data.OnClick(data.Open) end
			end
		end

		updateState()

		local ySize = service.TextService:GetTextSize(data.Name,14,Enum.Font.SourceSans,Vector2.new(62,999999)).Y
		app.Main.Size = UDim2.new(1,0,0,math.clamp(46+ySize,60,74))
		Main.BindUIText(app.Main.AppName,data.Name)

		app.Main.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				app.Main.BackgroundTransparency = 0
				app.Main.BackgroundColor3 = Settings.Theme.ButtonHover
			end
		end)
		

		app.Main.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				app.Main.BackgroundTransparency = data.Open and 0 or 1
				app.Main.BackgroundColor3 = Settings.Theme.Button
			end
		end)

		app.Main.MouseButton1Click:Connect(function()
			if data.Open then disable() else enable() end
		end)

		local window = data.Window
		if window then
			window.OnActivate:Connect(function() enable(true) end)
			window.OnDeactivate:Connect(function() disable(true) end)
		end

		app.Visible = true
		app.Parent = Main.AppsContainer
		Main.AppsFrame.CanvasSize = UDim2.new(0,0,0,Main.AppsContainerGrid.AbsoluteCellCount.Y*82 + 8)

		control.Enable = enable
		control.Disable = disable
		Main.MenuApps[data.Name] = control
		return control
	end

	Main.SetMainGuiOpen = function(val)
		Main.MainGuiOpen = val

		Main.MainGui.OpenButton.Text = val and Main.UIText("Close") or "Dex++"
		if val then Main.MainGui.OpenButton.MainFrame.Visible = true end
		Main.MainGui.OpenButton.MainFrame:TweenSize(val and UDim2.new(0,224,0,200) or UDim2.new(0,0,0,0),Enum.EasingDirection.Out,Enum.EasingStyle.Quad,0.2,true)
		--Main.MainGui.OpenButton.BackgroundTransparency = val and 0 or (Lib.CheckMouseInGui(Main.MainGui.OpenButton) and 0 or 0.2)
		service.TweenService:Create(Main.MainGui.OpenButton,TweenInfo.new(0.2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency = val and 0 or (Lib.CheckMouseInGui(Main.MainGui.OpenButton) and 0 or 0.2)}):Play()

		if Main.MainGuiMouseEvent then Main.MainGuiMouseEvent:Disconnect() end

		if not val then
			local startTime = tick()
			Main.MainGuiCloseTime = startTime
			coroutine.wrap(function()
				Lib.FastWait(0.2)
				if not Main.MainGuiOpen and startTime == Main.MainGuiCloseTime then Main.MainGui.OpenButton.MainFrame.Visible = false end
			end)()
		else
			Main.MainGuiMouseEvent = service.UserInputService.InputBegan:Connect(function(input)
				if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and not Lib.CheckMouseInGui(Main.MainGui.OpenButton) and not Lib.CheckMouseInGui(Main.MainGui.OpenButton.MainFrame) then

					Main.SetMainGuiOpen(false)
				end
			end)
		end
	end

	Main.CreateMainGui = function()
		local gui = create({
			{1,"ScreenGui",{IgnoreGuiInset=true,Name="MainMenu",}},
			{2,"TextButton",{AnchorPoint=Vector2.new(0.5,0),AutoButtonColor=false,BackgroundColor3=Color3.new(0.17647059261799,0.17647059261799,0.17647059261799),BorderSizePixel=0,Font=4,Name="OpenButton",Parent={1},Position=UDim2.new(0.5,0,0,2),Size=UDim2.new(0,55,0,32),Text="Dex++",TextColor3=Color3.new(1,1,1),TextSize=16,TextTransparency=0.20000000298023,}},
			{3,"UICorner",{CornerRadius=UDim.new(0,4),Parent={2},}},
			{4,"Frame",{AnchorPoint=Vector2.new(0.5,0),BackgroundColor3=Color3.new(0.17647059261799,0.17647059261799,0.17647059261799),ClipsDescendants=true,Name="MainFrame",Parent={2},Position=UDim2.new(0.5,0,1,-4),Size=UDim2.new(0,224,0,200),}},
			{5,"UICorner",{CornerRadius=UDim.new(0,4),Parent={4},}},
			{6,"Frame",{BackgroundColor3=Color3.new(0.20392157137394,0.20392157137394,0.20392157137394),Name="BottomFrame",Parent={4},Position=UDim2.new(0,0,1,-24),Size=UDim2.new(1,0,0,24),}},
			{7,"UICorner",{CornerRadius=UDim.new(0,4),Parent={6},}},
			{8,"Frame",{BackgroundColor3=Color3.new(0.20392157137394,0.20392157137394,0.20392157137394),BorderSizePixel=0,Name="CoverFrame",Parent={6},Size=UDim2.new(1,0,0,4),}},
			{9,"Frame",{BackgroundColor3=Color3.new(0.1294117718935,0.1294117718935,0.1294117718935),BorderSizePixel=0,Name="Line",Parent={8},Position=UDim2.new(0,0,0,-1),Size=UDim2.new(1,0,0,1),}},
			{10,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Settings",Parent={6},Position=UDim2.new(1,-48,0,0),Size=UDim2.new(0,24,1,0),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,}},
			{11,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://6578871732",ImageTransparency=0.20000000298023,Name="Icon",Parent={10},Position=UDim2.new(0,4,0,4),Size=UDim2.new(0,16,0,16),}},
			{12,"TextButton",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Font=3,Name="Information",Parent={6},Position=UDim2.new(1,-24,0,0),Size=UDim2.new(0,24,1,0),Text="",TextColor3=Color3.new(1,1,1),TextSize=14,}},
			{13,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://6578933307",ImageTransparency=0.20000000298023,Name="Icon",Parent={12},Position=UDim2.new(0,4,0,4),Size=UDim2.new(0,16,0,16),}},
			{14,"ScrollingFrame",{Active=true,AnchorPoint=Vector2.new(0.5,0),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderColor3=Color3.new(0.1294117718935,0.1294117718935,0.1294117718935),BorderSizePixel=0,Name="AppsFrame",Parent={4},Position=UDim2.new(0.5,0,0,0),ScrollBarImageColor3=Color3.new(0,0,0),ScrollBarThickness=4,Size=UDim2.new(0,222,1,-25),}},
			{15,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="Container",Parent={14},Position=UDim2.new(0,7,0,8),Size=UDim2.new(1,-14,0,2),}},
			{16,"UIGridLayout",{CellSize=UDim2.new(0,66,0,74),Parent={15},SortOrder=2,}},
			{17,"Frame",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Name="App",Parent={1},Size=UDim2.new(0,100,0,100),Visible=false,}},
			{18,"TextButton",{AutoButtonColor=false,BackgroundColor3=Color3.new(0.2352941185236,0.2352941185236,0.2352941185236),BorderSizePixel=0,Font=3,Name="Main",Parent={17},Size=UDim2.new(1,0,0,60),Text="",TextColor3=Color3.new(0,0,0),TextSize=14,}},
			{19,"ImageLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,Image="rbxassetid://6579106223",ImageRectSize=Vector2.new(32,32),Name="Icon",Parent={18},Position=UDim2.new(0.5,-16,0,4),ScaleType=4,Size=UDim2.new(0,32,0,32),}},
			{20,"TextLabel",{BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=1,BorderSizePixel=0,Font=3,Name="AppName",Parent={18},Position=UDim2.new(0,2,0,38),Size=UDim2.new(1,-4,1,-40),Text="Explorer",TextColor3=Color3.new(1,1,1),TextSize=14,TextTransparency=0.10000000149012,TextTruncate=1,TextWrapped=true,TextYAlignment=0,}},
			{21,"Frame",{BackgroundColor3=Color3.new(0,0.66666668653488,1),BorderSizePixel=0,Name="Highlight",Parent={18},Position=UDim2.new(0,0,1,-2),Size=UDim2.new(1,0,0,2),}},
		})
		Main.MainGui = gui
		Main.AppsFrame = gui.OpenButton.MainFrame.AppsFrame
		Main.AppsContainer = Main.AppsFrame.Container
		Main.AppsContainerGrid = Main.AppsContainer.UIGridLayout
		Main.AppTemplate = gui.App
		Main.MainGuiOpen = false

		local openButton = gui.OpenButton
		openButton.BackgroundTransparency = 0.2
		openButton.MainFrame.Size = UDim2.new(0,0,0,0)
		openButton.MainFrame.Visible = false
		openButton.MouseButton1Click:Connect(function()
			Main.SetMainGuiOpen(not Main.MainGuiOpen)
		end)

		openButton.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				service.TweenService:Create(Main.MainGui.OpenButton,TweenInfo.new(0,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency = 0}):Play()
			end
		end)

		openButton.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				service.TweenService:Create(Main.MainGui.OpenButton,TweenInfo.new(0,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency = Main.MainGuiOpen and 0 or 0.2}):Play()
			end
		end)
		
		local infoDexIntro, isInfoCD
		
		local languageButton = openButton.MainFrame.BottomFrame.Settings
		languageButton.Visible = true
		languageButton.Icon.Visible = false
		languageButton.Size = UDim2.new(0,48,1,0)
		languageButton.Position = UDim2.new(1,-76,0,0)
		languageButton.Text = getLanguage()
		languageButton.Activated:Connect(function()
			languageButton.Text = Main.CycleLanguage()
			Main.MainGui.OpenButton.Text = Main.MainGuiOpen and Main.UIText("Close") or "Dex++"
		end)
		
		openButton.MainFrame.BottomFrame.Information.MouseButton1Click:Connect(function()
			local duration = 1
			local Infos = {
				"Contributors >>",
				"Toon (IY Dex and PRs)",
				"Moon (Dex)",
				"Cazan (3D Preview)",
			}
			
			if isInfoCD then return end
			isInfoCD = true
			if not infoDexIntro then
				infoDexIntro = Main.CreateIntro("Running")
				
				coroutine.wrap(function()
					while infoDexIntro do
						for i,text in Infos do
							if not infoDexIntro then break end
							infoDexIntro.SetProgress(text,(1 / #Infos) * i)
							task.wait(duration)
						end
					end
				end)()
				
				Lib.FastWait(1.5)
				isInfoCD = false
			else
				coroutine.wrap(function()
					infoDexIntro.Close()
					infoDexIntro = nil
					
					Lib.FastWait(1.5)
					isInfoCD = false
				end)()
			end
		end)

		-- Create Main Apps
		Main.CreateApp({Name = "Explorer", IconMap = Main.LargeIcons, Icon = "Explorer", Open = true, Window = Explorer.Window})

		Main.CreateApp({Name = "Properties", IconMap = Main.LargeIcons, Icon = "Properties", Open = true, Window = Properties.Window})

		local cptsOnMouseClick = nil
		Main.CreateApp({Name = "Click part to select", IconMap = Main.LargeIcons, Icon = 6, OnClick = function(callback)
			if callback then
				local mouse = Main.Mouse
				cptsOnMouseClick = mouse.Button1Down:Connect(function()
					pcall(function()
						local object = mouse.Target
						if nodes[object] then
							selection:Set(nodes[object])
							Explorer.ViewNode(nodes[object])
						end
					end)
				end)
			else if cptsOnMouseClick ~= nil then cptsOnMouseClick:Disconnect() cptsOnMouseClick = nil end end
		end})

		Main.CreateApp({Name = "Notepad", IconMap = Main.LargeIcons, Icon = "Script_Viewer", Window = ScriptViewer.Window})
		
		Main.CreateApp({Name = "Console", IconMap = Main.LargeIcons, Icon = "Output", Window = Console.Window})
		
		Main.CreateApp({Name = "Save Instance", IconMap = Main.LargeIcons, Icon = "Watcher", Window = SaveInstance.Window})
		
		Main.CreateApp({Name = "3D Viewer", IconMap = Explorer.LegacyClassIcons, Icon = 54, Window = ModelViewer.Window})

		--Main.CreateApp({Name = "Secret Service Panel", IconMap = Main.LargeIcons, Icon = "Output", Window = SecretServicePanel.Window})


		Lib.ShowGui(gui)
	end

	Main.SetupFilesystem = function()
		if not env.writefile or not env.makefolder then return end

		local writefile,makefolder = env.writefile,env.makefolder

		makefolder("dex")
		makefolder("dex/assets")
		makefolder("dex/saved")
		makefolder("dex/plugins")
		makefolder("dex/ModuleCache")
	end

	Main.LocalDepsUpToDate = function()
		return Main.DepsVersionData and Main.ClientVersion == Main.DepsVersionData[1]
	end

	Main.Init = function()
		Main.Elevated = pcall(function() local a = game:GetService("CoreGui"):GetFullName() end)
		
		if writefile and isfile and not isfile("DexSettings.json") then
			writefile("DexSettings.json", Main.ExportSettings())
		end
		
		Main.InitEnv()
		Main.LoadSettings()
		if service.UserInputService.TouchEnabled and Settings.Window then Settings.Window.Transparency=0 end
		Main.SetupFilesystem()

		-- Load Lib
		local intro = Main.CreateIntro("Initializing Library")
		Lib = Main.LoadModule("Lib")
		Lib.FastWait()

		-- Init other stuff
		Main.IncompatibleTest()

		-- Init icons
		Main.MiscIcons = Lib.IconMap.new("rbxassetid://6511490623",256,256,16,16)
		Main.MiscIcons:SetDict({
			Reference = 0,             Cut = 1,                         Cut_Disabled = 2,      Copy = 3,               Copy_Disabled = 4,    Paste = 5,                Paste_Disabled = 6,
			Delete = 7,                Delete_Disabled = 8,             Group = 9,             Group_Disabled = 10,    Ungroup = 11,         Ungroup_Disabled = 12,    TeleportTo = 13,
			Rename = 14,               JumpToParent = 15,               ExploreData = 16,      Save = 17,              CallFunction = 18,    CallRemote = 19,          Undo = 20,
			Undo_Disabled = 21,        Redo = 22,                       Redo_Disabled = 23,    Expand_Over = 24,       Expand = 25,          Collapse_Over = 26,       Collapse = 27,
			SelectChildren = 28,       SelectChildren_Disabled = 29,    InsertObject = 30,     ViewScript = 31,        AddStar = 32,         RemoveStar = 33,          Script_Disabled = 34,
			LocalScript_Disabled = 35, Play = 36,                       Pause = 37,            Rename_Disabled = 38,   Empty = 1000
		})
		Main.LargeIcons = Lib.IconMap.new("rbxassetid://6579106223",256,256,32,32)
		Main.LargeIcons:SetDict({
			Explorer = 0, Properties = 1, Script_Viewer = 2, Watcher = 3, Output = 4
		})
		
		--[[ Loading bypasses
		intro.SetProgress("Loading Adonis Bypass",0.1)
		pcall(Main.LoadAdonisBypass)
		
		intro.SetProgress("Loading GC Bypass",0.2)
		pcall(Main.LoadGCBypass)]]

		-- Fetch version if needed
		intro.SetProgress("Fetching Roblox Version",0.3)
		if Main.Elevated then
			local fileVer = Lib.ReadFile("dex/deps_version.dat")
			Main.ClientVersion = Version()
			if fileVer then
				Main.DepsVersionData = string.split(fileVer,"\n")
				if Main.LocalDepsUpToDate() then
					Main.RobloxVersion = Main.DepsVersionData[2]
				end
			end
			
			Main.RobloxVersion = Main.RobloxVersion or oldgame:HttpGet("https://clientsettings.roblox.com/v2/client-version/WindowsStudio64/channel/LIVE"):match("(version%-[%w]+)")
		end

		-- Fetch external deps
		intro.SetProgress("Fetching API",0.35)
		API = Main.FetchAPI(
			function()
				intro.SetProgress("Downloading API definitions",0.4)
			end,
			function()
				intro.SetProgress("Downloading API definitions",0.45)
			end,
			function()
				intro.SetProgress("Still downloading API definitions",0.475)
			end
		)
		Lib.FastWait()
		intro.SetProgress("Fetching RMD",0.5)
		RMD = Main.FetchRMD()
		Lib.FastWait()

		-- Save external deps locally if needed
		if Main.Elevated and env.writefile and not Main.LocalDepsUpToDate() then
			env.writefile("dex/deps_version.dat",Main.ClientVersion.."\n"..Main.RobloxVersion)
			env.writefile("dex/rbx_api.dat",Main.RawAPI)
			env.writefile("dex/rbx_rmd.dat",Main.RawRMD)
		end

		-- Load other modules
		intro.SetProgress("Loading Modules",0.75)
		Main.AppControls.Lib.InitDeps(Main.GetInitDeps()) -- Missing deps now available
		Main.LoadModules()
		Lib.FastWait()

		-- Init other modules
		intro.SetProgress("Initializing Modules",0.9)
		Explorer.Init()
		Properties.Init()
		ScriptViewer.Init()
		Console.Init()
		SaveInstance.Init()
		ModelViewer.Init()
		
		--SecretServicePanel.Init()
		
		Lib.FastWait()

		-- Done
		intro.SetProgress("Complete",1)
		coroutine.wrap(function()
			Lib.FastWait(1.25)
			intro.Close()
		end)()

		-- Init window system, create main menu, show explorer and properties
		Lib.Window.Init()
		Main.CreateMainGui()
		Explorer.Window:Show({Align = "right", Pos = 1, Size = 0.5, Silent = true})
		Properties.Window:Show({Align = "right", Pos = 2, Size = 0.5, Silent = true})
		
		Lib.DeferFunc(function() Lib.Window.ToggleSide("right") end)
	end

	return Main
end)()

-- Start
Main.Init()

--for i,v in pairs(Main.MissingEnv) do print(i,v) end