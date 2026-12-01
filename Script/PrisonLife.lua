local CanCollideBypassInstalled = false
local OldIndex

pcall(function()
    if type(hookmetamethod) ~= "function" or type(checkcaller) ~= "function" then
        return
    end

    OldIndex = hookmetamethod(game, "__newindex", function(self, property, value)
        local objectName = tostring(self)
        local protectedPart = objectName == "Head"
            or objectName == "Torso"
            or objectName == "UpperTorso"
            or objectName == "LowerTorso"

        if protectedPart and property == "CanCollide" and not checkcaller() then
            return
        end

        return OldIndex(self, property, value)
    end)
    CanCollideBypassInstalled = true
end)

-- ==========================================
-- [2] ส่วนสคริปต์หลัก
-- ==========================================
local char=string.char;
local byte=string.byte;
local sub=string.sub;
local bitlib=bit32 or bit;
local bxor=bitlib.bxor;
local concat=table.concat;
local insert=table.insert;
local function xorDecode(encodedText, decodeKey) local decodedBytes={};
for v383=1, #v142 do insert(decodedBytes,char(bxor(byte(sub(v142,v383,v383 + 1 )),byte(sub(v143,1 + (v383% #v143) ,1 + (v383% #v143) + 1 )))%256 ))
end return concat(decodedBytes)
end local Players=game:GetService("Players")
repeat task.wait()
until game:IsLoaded() local LocalPlayer=Players.LocalPlayer or Players.PlayerAdded:Wait();
task.wait(1 )
print("--------------------------------------------------------")
print("VOID - เมนูชีวิตในคุก")
print("--------------------------------------------------------")
-- ===== VOIDGUI COMPATIBILITY LAYER =====
-- UI จะถูกสร้างหลังจากประกาศฟังก์ชันระบบหลักแล้ว
local UI = nil
local Library = {}
function Library:Notify(data)
    if UI and UI.Notify then
        local title = data and data.Title or "VOID"
        local description = data and data.Description or ""
        local message = (description ~= "" and (tostring(title) .. " • " .. tostring(description))) or tostring(title)
        UI.Notify(message, (data and data.Time) or 2)
    end
end
local RunService=game:GetService("RunService")
local UserInputService=game:GetService("UserInputService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Workspace=game:GetService("Workspace")
local Debris=game:GetService("Debris")
local Camera=Workspace.CurrentCamera;

-- ===== Unlimited Camera Zoom =====
-- ทำงานอัตโนมัติเมื่อสคริปต์เริ่ม และคืนค่ากล้องเดิมตอน unload
local UnlimitedZoomEnabled = true
local OriginalCameraMaxZoomDistance
local UnlimitedZoomConnection

pcall(function()
    OriginalCameraMaxZoomDistance = LocalPlayer.CameraMaxZoomDistance
    LocalPlayer.CameraMaxZoomDistance = 1000000
end)

UnlimitedZoomConnection = RunService.Heartbeat:Connect(function()
    if not UnlimitedZoomEnabled then return end
    pcall(function()
        if LocalPlayer.CameraMaxZoomDistance < 1000000 then
            LocalPlayer.CameraMaxZoomDistance = 1000000
        end
    end)
end)

local function disableUnlimitedZoom()
    UnlimitedZoomEnabled = false
    if UnlimitedZoomConnection then
        UnlimitedZoomConnection:Disconnect()
        UnlimitedZoomConnection = nil
    end
    if OriginalCameraMaxZoomDistance then
        pcall(function()
            LocalPlayer.CameraMaxZoomDistance = OriginalCameraMaxZoomDistance
        end)
    end
end
local Player=Players.LocalPlayer;
local Teams=game:GetService("Teams")
local GuardsTeam=Teams:FindFirstChild("Guards")
local InmatesTeam=Teams:FindFirstChild("Inmates")
local CriminalsTeam=Teams:FindFirstChild("Criminals")
local Settings={["enabled"]=true,["teamcheck"]=true,["wallcheck"]=true,["deathcheck"]=true,["ffcheck"]=true,["vehiclecheck"]=true,["criminalsnoinnmates"]=true,["inmatesnocriminals"]=true,["shieldbreaker"]=true,["hitchance"]=341 -(241) ,["fov"]=150,["showfov"]=true,["aimpart"]="Head",["randomparts"]=false,["partslist"]={"Head","Torso","Left Arm","Right Arm"},["missspread"]=5,["autoshoot"]=true,["autoshootdelay"]=0.12 ,["autoshootstartdelay"]=0.2 ,["prioritizeclosest"]=true,["targetstickiness"]=true,["targetstickinessduration"]=0.6 ,["Aimbot"]={["Enabled"]=false,["FOV"]=100 ,["Smoothness"]=0.5 ,["TargetPart"]="Head",["TeamCheck"]=true,["VisibleCheck"]=true,["IgnoreIfSilentAim"]=true},["esp"]=true,["espShowBox"]=true,["espShowName"]=true,["espShowHealth"]=true,["espShowDistance"]=true,["espMaxDistance"]=500 ,["espBoxThickness"]=2 ,["espTextSize"]=13 ,["fireRateMultiplier"]=1 ,["infiniteAmmo"]=false,["autoReload"]=false,["autoReloadThreshold"]=5,["vehicleSpeedEnabled"]=false,["vehicleSpeed"]=150};
local CurrentTarget=nil;
-- ===== Vehicle Speed v2 =====
-- Applies to VehicleSeat plus the vehicle's network-owned root assembly.
local VehicleOriginalValues = setmetatable({}, { __mode = "k" })
local VehicleSpeedLastUpdate = 0

local function restoreVehicleSpeeds()
    for seat, values in pairs(VehicleOriginalValues) do
        if seat and seat.Parent then
            pcall(function()
                seat.MaxSpeed = values.maxSpeed
                seat.Torque = values.torque
                seat.TurnSpeed = values.turnSpeed
            end)
        end
        VehicleOriginalValues[seat] = nil
    end
end

local function getVehicleRoot(seat)
    local root = seat.AssemblyRootPart
    if root and root:IsA("BasePart") then
        return root
    end
    local model = seat:FindFirstAncestorOfClass("Model")
    if model and model.PrimaryPart then
        return model.PrimaryPart
    end
    return seat
end

local function updateVehicleSpeed()
    if not Settings.vehicleSpeedEnabled then
        restoreVehicleSpeeds()
        return
    end
    local now = os.clock()
    if now - VehicleSpeedLastUpdate < 0.05 then
        return
    end
    VehicleSpeedLastUpdate = now

    local character = Player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local seat = humanoid and humanoid.SeatPart
    if not seat or not seat:IsA("VehicleSeat") then
        return
    end

    if not VehicleOriginalValues[seat] then
        VehicleOriginalValues[seat] = {
            maxSpeed = seat.MaxSpeed,
            torque = seat.Torque,
            turnSpeed = seat.TurnSpeed,
        }
    end

    local wanted = math.clamp(tonumber(Settings.vehicleSpeed) or 150, 20, 500)
    pcall(function()
        seat.MaxSpeed = wanted
        seat.Torque = math.max(seat.Torque, wanted * 2)
        seat.TurnSpeed = math.max(seat.TurnSpeed, wanted * 0.5)
        seat:SetAttribute("MaxSpeed", wanted)
        seat:SetAttribute("VehicleSpeed", wanted)
    end)

    local throttle = seat.ThrottleFloat
    if math.abs(throttle) > 0.01 then
        local root = getVehicleRoot(seat)
        if root and root:IsA("BasePart") then
            local current = root.AssemblyLinearVelocity
            local direction = seat.CFrame.LookVector * throttle
            local horizontal = Vector3.new(direction.X, 0, direction.Z)
            if horizontal.Magnitude > 0.01 then
                horizontal = horizontal.Unit * wanted
                pcall(function()
                    root.AssemblyLinearVelocity = Vector3.new(horizontal.X, current.Y, horizontal.Z)
                end)
            end
        end
    end
end

RunService.Heartbeat:Connect(function()
    pcall(updateVehicleSpeed)
end)

local RandomGenerator=Random.new()
local LastShotTime=0;
local AutoShootLoopActive=false;
local AutoShootDelay=0.15;
local TargetPartOverride=nil;
local TargetIndex=0;
local TargetPlayer=nil;
local SilentAimActive=false;
local ShotsFired=1234 -(1234);
local LastTargetDistance=0;
local SilentAimConnection=nil;
local InputConnection=nil;
local ESPObjects={};
local FOVCircle;
local DrawingSupported=pcall(function() local v147=0;
local v148;
while true do if (v147==0) then v148=Drawing.new("Circle")
v148:Remove()
break;
end end end)
if DrawingSupported then local v384=0;
local v385;
while true do if (0==v384) then v385=0;
while true do if (v385==(0)) then FOVCircle=Drawing.new("Circle")
FOVCircle.Color=Color3.fromRGB(255 ,1223 -(968) ,255)
v385=1;
end if (v385==3) then FOVCircle.Thickness=803 -(801);
FOVCircle.Visible=false;
v385=4;
end if (2==v385) then FOVCircle.Filled=false;
FOVCircle.NumSides=64;
v385=331 -(328);
end if (4==v385) then print("[OK] FOV Circle created!")
break;
end if (v385==1) then FOVCircle.Radius=Settings.fov;
FOVCircle.Transparency=0.8;
v385=849 -(847);
end end break;
end end end local AimbotConnection=nil;
-- ===== Aimbot / Targeting =====
local function isAlive(v149) if ( not v149 or  not v149.Character) then return false;
end local v150=v149.Character:FindFirstChildOfClass("Humanoid")
return v150 and (v150.Health>(0));
end local function isVisible(v151) if  not Settings.Aimbot.VisibleCheck then return true;
end if  not isAlive(v151) then return false;
end local v152=v151.Character:FindFirstChild(Settings.Aimbot.TargetPart)
if  not v152 then return false;
end local v153=Camera.CFrame.Position;
local v154=v152.Position-v153;
local v155=RaycastParams.new()
v155.FilterDescendantsInstances={Player.Character};
v155.FilterType=Enum.RaycastFilterType.Blacklist;
local v159=workspace:Raycast(v153,v154,v155)
return v159 and v159.Instance and v159.Instance:IsDescendantOf(v151.Character);
end local function getAimbotTarget() local v160=1672 -(1672);
local v161;
local v162;
local v163;
while true do if (2==v160) then return v161;
end if (1==v160) then local v435=0;
while true do if (v435==1) then v160=2;
break;
end if (v435==0) then v163=Vector2.new(Camera.ViewportSize.X/(2) ,Camera.ViewportSize.Y/(2) )
for v606,v607 in ipairs(Players:GetPlayers()) do if ((v607~=Player) and isAlive(v607)) then if (Settings.Aimbot.TeamCheck and (v607.Team==Player.Team)) then else local v677=v607.Character:FindFirstChild(Settings.Aimbot.TargetPart)
if v677 then local v705=0;
local v706;
local v707;
while true do if (v705==0) then v706,v707=Camera:WorldToViewportPoint(v677.Position)
if (v707 and (v706.Z>0)) then local v736=(Vector2.new(v706.X,v706.Y) -v163).Magnitude;
if ((v736<v162) and isVisible(v607)) then v162=v736;
v161=v607;
end end break;
end end end end end end v435=1;
end end end if (v160==(0)) then v161=nil;
v162=Settings.Aimbot.FOV;
v160=1;
end end end local function updateAimbot() local v164=0;
local v165;
local v166;
local v167;
local v168;
local v169;
while true do if (v164==1) then local v437=0;
while true do if (v437==(0)) then v167=nil;
v168=nil;
v437=1;
end if ((1)==v437) then v164=2;
break;
end end end if (v164==(494 -(494))) then v165=0;
v166=nil;
v164=364 -(363);
end if (v164==(2)) then v169=nil;
while true do if (v165==(721 -(721))) then local v573=0;
while true do if (v573==1) then v165=1;
break;
end if (0==v573) then v166=getAimbotTarget()
if  not v166 then return;
end v573=1;
end end end if (v165==(1661 -(1658))) then Camera.CFrame=Camera.CFrame:Lerp(v169,Settings.Aimbot.Smoothness)
break;
end if (v165==(1900 -(1899))) then v167=v166.Character and v166.Character:FindFirstChild(Settings.Aimbot.TargetPart);
if  not v167 then return;
end v165=1371 -(1369);
end if (v165==(190 -(188))) then v168=Camera.CFrame.Position;
v169=CFrame.new(v168,v167.Position)
v165=3;
end end break;
end end end local function enableAimbot() if AimbotConnection then return;
end AimbotConnection=RunService.RenderStepped:Connect(function() if  not Settings.Aimbot.Enabled then return;
end if (Settings.Aimbot.IgnoreIfSilentAim and Settings.enabled) then return;
end pcall(updateAimbot)
end)
print("[OK] Aimbot enabled")
end local function disableAimbot() if AimbotConnection then AimbotConnection:Disconnect()
AimbotConnection=nil;
end print("[INFO] Aimbot disabled")
end print("[OK] Aimbot system loaded!")
local AimRaycastParams=RaycastParams.new()
AimRaycastParams.FilterType=Enum.RaycastFilterType.Exclude;
AimRaycastParams.IgnoreWater=true;
local BodyPartAliases={["Torso"]={"Torso","UpperTorso","LowerTorso"},["Left Arm"]={"Left Arm","LeftUpperArm","LeftLowerArm"},["Right Arm"]={"Right Arm","RightUpperArm","RightLowerArm"},["Left Leg"]={"Left Leg","LeftUpperLeg","LeftLowerLeg"},["Right Leg"]={"Right Leg","RightUpperLeg","RightLowerLeg"}};
-- ===== Silent Aim / Hit Validation =====
-- Readability pass 16: obvious parameter names only; control-flow preserved.
local function findBodyPart(character,partName) if  not character then return nil;
end local v172=character:FindFirstChild(partName)
if v172 then return v172;
end local v173=BodyPartAliases[partName];
if v173 then for v438,v439 in ipairs(v173) do local v440=1709 -(1709);
local v441;
while true do if (v440==(1597 -(1597))) then v441=character:FindFirstChild(v439)
if v441 then return v441;
end break;
end end end end return character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Head");
end local function getAimPart(character) if  not character then return nil;
end if Settings.shieldbreaker then local v410=character:FindFirstChild("RiotShieldPart")
if (v410 and v410:IsA("BasePart")) then local v506=838 -(838);
local v507;
while true do if (0==v506) then v507=v410:GetAttribute("Health")
if (v507 and (v507>0)) then return v410;
end break;
end end end end local v175;
if Settings.randomparts then local v411=0;
local v412;
while true do if (v411==(0)) then v412=Settings.partslist;
v175=(v412 and ( #v412>(0)) and v412[RandomGenerator:NextInteger(1 , #v412)]) or "Head";
break;
end end else v175=Settings.aimpart;
end return findBodyPart(character,v175)
end local function isDead(player) local v177=765 -(765);
local v178;
while true do local v386=0;
while true do if (v386==0) then if (v177==0) then if ( not player or  not player.Character) then return true;
end v178=player.Character:FindFirstChildOfClass("Humanoid")
v177=1396 -(1395);
end if (v177==(1)) then return  not v178 or (v178.Health<=0);
end break;
end end end end local function hasForceField(player) if ( not player or  not player.Character) then return false;
end return player.Character:FindFirstChildOfClass("ForceField")~=nil;
end local function isInVehicle(player) local v181=0;
local v182;
while true do if ((0)==v181) then if ( not player or  not player.Character) then return false;
end v182=player.Character:FindFirstChildOfClass("Humanoid")
v181=1351 -(1350);
end if (v181==(1)) then if  not v182 then return false;
end return v182.SeatPart~=nil;
end end end local function hasLineOfSight(v183,v184,v185) local v186=0;
local v187;
local v188;
local v189;
local v190;
local v191;
while true do if (v186==(1)) then v188={v187};
if v185 then table.insert(v188,v185)
end v186=1883 -(1881);
end if (v186==3) then v190=Workspace:Raycast(v183,v189,AimRaycastParams)
if  not v190 then return false;
end v186=1776 -(1772);
end if (v186==(266 -(262))) then local v442=0;
while true do if (v442==0) then v191=v190.Instance;
return  not (v191 and v191:IsDescendantOf(v185))
end end end if (v186==2) then AimRaycastParams.FilterDescendantsInstances=v188;
v189=v184-v183;
v186=780 -(777);
end if ((0)==v186) then v187=Player.Character;
if  not v187 then return true;
end v186=1;
end end end local function isValidTarget(v192) if ( not v192 or (v192==Player) or  not v192.Character) then return false;
end if  not getAimPart(v192.Character) then return false;
end if (Settings.deathcheck and isDead(v192)) then return false;
end if (Settings.ffcheck and hasForceField(v192)) then return false;
end if (Settings.vehiclecheck and isInVehicle(v192)) then return false;
end if (Settings.teamcheck and (v192.Team==Player.Team)) then return false;
end if Settings.criminalsnoinnmates then if ((Player.Team==CriminalsTeam) and (v192.Team==InmatesTeam)) then return false;
end end if Settings.inmatesnocriminals then if ((Player.Team==InmatesTeam) and (v192.Team==CriminalsTeam)) then return false;
end end return true;
end local function isTargetValid(v193) if  not isValidTarget(v193) then return false;
end if Settings.wallcheck then local v414=0;
local v415;
local v416;
local v417;
while true do if (v414==1) then v417=getAimPart(v193.Character)
if (v416 and v417) then if hasLineOfSight(v416.Position,v417.Position,v193.Character) then return false;
end end break;
end if (v414==(1675 -(1675))) then v415=Player.Character;
v416=v415 and v415:FindFirstChild("Head");
v414=1;
end end end return true;
end local function rollHitChance() local v194=0;
local v195;
while true do local v387=0;
while true do if (v387==(549 -(549))) then if (v194==1) then return AutoShootLoopActive;
end if ((0)==v194) then v195=os.clock()
if ((v195-LastShotTime)>AutoShootDelay) then local v635=105 -(105);
local v636;
while true do if (v635==(1)) then if (v636>=(100)) then AutoShootLoopActive=true;
elseif (v636<=(0)) then AutoShootLoopActive=false;
else AutoShootLoopActive=RandomGenerator:NextInteger(763 -(762) ,100 )<=v636;
end break;
end if (v635==(0)) then LastShotTime=v195;
v636=Settings.hitchance;
v635=1;
end end end v194=1;
end break;
end end end end local function applyMissSpread(v196) local v197=0;
local v198;
local v199;
local v200;
local v201;
while true do if (v197==0) then v198=Settings.missspread;
v199=RandomGenerator:NextNumber() * math.pi * (2);
v197=1;
end if (v197==(2)) then return v196 + Vector3.new(math.cos(v199) * v200 ,v201,math.sin(v199) * v200 );
end if ((508 -(507))==v197) then v200=RandomGenerator:NextNumber() * v198;
v201=(RandomGenerator:NextNumber() -(0.5)) * v198;
v197=2;
end end end local function getSilentAimTarget(fovRadius) fovRadius=fovRadius or Settings.fov;
local camera=Camera;
if not camera then return nil,nil;
end local inputType=UserInputService:GetLastInputType()
local isTouchOrLocked=(inputType==Enum.UserInputType.Touch) or (UserInputService.MouseBehavior==Enum.MouseBehavior.LockCenter);
local v206;
if isTouchOrLocked then local v418=0;
local v419;
while true do if (v418==0) then v419=camera.ViewportSize;
v206=Vector2.new(v419.X/(2) ,v419.Y/2 )
break;
end end else v206=UserInputService:GetMouseLocation()
end local v207=os.clock()
if (Settings.targetstickiness and TargetPartOverride and ((v207-TargetIndex)<Settings.targetstickinessduration)) then if isTargetValid(TargetPartOverride) then local v508=0;
local v509;
while true do if (v508==(0)) then v509=getAimPart(TargetPartOverride.Character)
if v509 then local v647=0;
local v648;
local v649;
local v650;
while true do if (v647==0) then v648=0;
v649=nil;
v647=1;
end if (v647==(87 -(86))) then v650=nil;
while true do if ((0)==v648) then v649,v650=camera:WorldToViewportPoint(v509.Position)
if (v650 and (v649.Z>0)) then local v729=(Vector2.new(v649.X,v649.Y) -v206).Magnitude;
if v729<fovRadius then return TargetPartOverride,v509.Position;
end end break;
end end break;
end end end break;
end end end end local v208={};
for v388,v389 in ipairs(Players:GetPlayers()) do if isValidTarget(v389) then local v446=getAimPart(v389.Character)
if v446 then local v543,v544=camera:WorldToViewportPoint(v446.Position)
if (v544 and (v543.Z>(181 -(181)))) then local v608=(Vector2.new(v543.X,v543.Y) -v206).Magnitude;
if v608<fovRadius then v208[ #v208 + (1) ]={["player"]=v389,["dist"]=v608,["part"]=v446};
end end end end end if Settings.prioritizeclosest then table.sort(v208,function(v447,v448) return v447.dist<v448.dist;
end)
end for v390,v391 in ipairs(v208) do if isTargetValid(v391.player) then local v449=0;
while true do if (v449==(0)) then if (v391.player~=TargetPartOverride) then local v637=0;
local v638;
while true do if (v637==(0)) then v638=380 -(380);
while true do if ((1083 -(1083))==v638) then TargetPartOverride=v391.player;
TargetIndex=v207;
break;
end end break;
end end end return v391.player,v391.part.Position;
end end end end TargetPartOverride=nil;
return nil,nil;
end local function identityFunction(v209) return function(...) return v209(...)
end;
end local function hookCastRay() local castRayFunction=nil;
pcall(function() local v392=0;
local v393;
while true do if (v392==(230 -(230))) then v393=filtergc("function",{["Name"]="castRay"},true)
if v393 then if ((type(v393)=="table") and ( #v393>0)) then castRayFunction=v393[114 -(113) ];
elseif (type(v393)=="function") then castRayFunction=v393;
end end break;
end end end)
if  not castRayFunction then pcall(function() for v510,v511 in pairs(getgc(true)) do if (type(v511)=="function") then local v577=debug.getinfo(v511)
if (v577 and (v577.name=="castRay")) then castRayFunction=v511;
break;
end end end end)
end if ( not castRayFunction or (type(castRayFunction)~="function")) then local v420=0;
while true do if (v420==0) then warn("[ERROR] Not foi possible encontrar castRay")
return false;
end end end local hookSucceeded=pcall(function() TargetPlayer=hookfunction(castRayFunction,identityFunction(function(rayOrigin,rayDirection,...) local hookState=0;
local silentTarget;
local silentPosition;
while true do if (hookState==(0)) then if  not Settings.enabled then return TargetPlayer(rayOrigin,rayDirection,...)
end silentTarget,silentPosition=getSilentAimTarget(Settings.fov)
hookState=1;
end if (hookState==1) then if (silentTarget and silentTarget.Character) then local v609=1036 -(1036);
local v610;
while true do if (v609==0) then v610=rollHitChance()
if v610 then local v687=0;
local v688;
while true do if (v687==(0)) then v688=getAimPart(silentTarget.Character)
if v688 then return v688,v688.Position;
end break;
end end elseif (Settings.missspread>(0)) then local v711=0;
local v712;
while true do if (v711==(811 -(811))) then v712=getAimPart(silentTarget.Character)
if v712 then local v737=0;
local v738;
while true do if (v737==(0)) then v738=applyMissSpread(v712.Position)
return TargetPlayer(rayOrigin,v738,...)
end end end break;
end end end break;
end end end return TargetPlayer(rayOrigin,rayDirection,...)
end end end))
end)
if hookSucceeded then print("[OK] castRay hooked successfully!")
return true;
else local v426=0;
while true do if ((589 -(589))==v426) then warn("[ERROR] Failed to hook castRay")
return false;
end end end end local v93=hookCastRay()
if  not v93 then SilentAimActive=false;
task.spawn(function() local v427=0;
local v428;
while true do if (v427==0) then v428=0;
while true do if (v428==0) then for v652=1 ,10 do task.wait(0.5)
if hookCastRay() then SilentAimActive=true;
print("[OK] castRay hooked after attempt "   .. v652 )
Library:Notify({["Title"]="[OK] Silent Aim",["Description"]="Hook succeeded!",["Time"]=3 })
break;
end end if  not SilentAimActive then warn("[ERROR] Failed to hook castRay after 10 attempts")
end break;
end end break;
end end end)
else SilentAimActive=true;
end local v94=nil;
local v95=nil;
pcall(function() v94=ReplicatedStorage:FindFirstChild("GunRemotes")
if v94 then v95=v94:FindFirstChild("FuncReload")
end end)
if v95 then print("[OK] FuncReload found!")
else warn("[ERROR] FuncReload not encontrado")
end -- ===== Weapon Mods / Shooting =====
local function updateFireRate(weapon) if  not weapon then return;
end local originalFireRate=weapon:GetAttribute("OriginalFireRate")
if  not originalFireRate then originalFireRate=weapon:GetAttribute("FireRate") or 0.12;
weapon:SetAttribute("OriginalFireRate",originalFireRate)
end local newFireRate=originalFireRate/Settings.fireRateMultiplier;
weapon:SetAttribute("FireRate",newFireRate)
end

-- ===== Replacement weapon mod / unlimited-ammo helper =====
-- Uses the requested tool attributes and runs in a spawned task so it does not
-- block the rest of the UI/script from loading.
local function applyGunMod(tool)
    if not tool or not tool:IsA("Tool") then
        return
    end
    tool:SetAttribute("FireRate", 0)
    tool:SetAttribute("ReloadTime", 0)
end

local function scanAllGunTools()
    local backpack = Player:FindFirstChildOfClass("Backpack")
    if backpack then
        for _, tool in ipairs(backpack:GetChildren()) do
            if Settings.infiniteAmmo then
                applyGunMod(tool)
            end
        end
    end

    local character = Player.Character
    if character then
        for _, tool in ipairs(character:GetChildren()) do
            if Settings.infiniteAmmo then
                applyGunMod(tool)
            end
        end
    end
end

task.spawn(function()
    while true do
        if Settings.infiniteAmmo then
            pcall(scanAllGunTools)
        end
        task.wait(1)
    end
end)

local v98=0
local function autoReload(weapon)
    if not weapon or not Settings.autoReload then
        return
    end
    local currentTime=tick()
    local currentAmmo=weapon:GetAttribute("Local_CurrentAmmo") or weapon:GetAttribute("CurrentAmmo") or 0
    if currentAmmo<=Settings.autoReloadThreshold and (currentTime-v98)>=0.2 then
        v98=currentTime
        if v95 then
            pcall(function() v95:InvokeServer() end)
        end
    end
end
local LastWeaponModUpdate=0;
RunService.Heartbeat:Connect(function() local v222=0;
local v223;
local v224;
while true do if (v222==(0)) then local v450=0;
local v451;
while true do if (v450==(0)) then v451=0;
while true do if (v451==(1037 -(1036))) then v222=1;
break;
end if ((0)==v451) then v223=tick()
if ((v223-LastWeaponModUpdate)<(905.05 -(905))) then return;
end v451=1;
end end break;
end end end if (v222==(1675 -(1673))) then if  not v224 then return;
end pcall(function() updateFireRate(v224)
updateAmmoDisplay(v224)
autoReload(v224)
end)
break;
end if (v222==(1)) then LastWeaponModUpdate=v223;
v224=CurrentTarget;
v222=268 -(266);
end end end)
print("[OK] Weapon Mods loaded!")
local ShootEvent=ReplicatedStorage:WaitForChild("GunRemotes"):WaitForChild("ShootEvent")
local function getEquippedGun() local v225=0;
local v226;
while true do if (v225==(1)) then for v512,v513 in ipairs(v226:GetChildren()) do if (v513:IsA("Tool") and (v513:GetAttribute("ToolType")=="Gun")) then return v513;
end end return nil;
end if (v225==0) then v226=Player.Character;
if  not v226 then return nil;
end v225=1;
end end end local function createBulletTrail(v227,v228,v229) local v230=0;
local v231;
local v232;
while true do if (v230==(0)) then v231=(v228-v227).Magnitude;
v232=Instance.new("Part")
v232.Name="BulletTrail";
v232.Anchored=true;
v230=338 -(337);
end if (v230==(2)) then v232.Size=Vector3.new(0.1,0.1,v231)
v232.CFrame=CFrame.new(v227,v228) * CFrame.new(0 ,1470 -(1470) , -v231/(1673 -(1671)) );
v232.Transparency=58.5 -(58);
if v229 then v232.BrickColor=BrickColor.new("Cyan")
v232.Size=Vector3.new(0.2,0.2 ,v231)
else v232.BrickColor=BrickColor.Yellow()
end v230=3;
end if (v230==(1)) then v232.CanCollide=false;
v232.CanQuery=false;
v232.CanTouch=false;
v232.Material=Enum.Material.Neon;
v230=2;
end if ((3)==v230) then v232.Parent=workspace;
Debris:AddItem(v232,(v229 and 0.8) or 0.1 )
break;
end end end local function autoShoot() local v233=0;
local currentTime;
local fireRate;
local character;
local head;
local muzzle;
local muzzlePosition;
local silentTarget;
local targetDistance;
local aimPart;
local currentAmmo;
local isTaser;
local hitConfirmed;
local projectileCount;
local shotData;
local remainingAmmo;
local weaponHandle;
while true do if (v233==2) then silentTarget,targetDistance=getSilentAimTarget(Settings.fov)
if ( not silentTarget or  not isTargetValid(silentTarget)) then local v549=0;
while true do if (v549==0) then SilentAimConnection=nil;
return;
end end end if (silentTarget~=SilentAimConnection) then local v550=0;
while true do if (v550==(0)) then LastTargetDistance=currentTime;
SilentAimConnection=silentTarget;
break;
end end end if ((currentTime-LastTargetDistance)<Settings.autoshootstartdelay) then return;
end aimPart=getAimPart(silentTarget.Character)
v233=3;
end if (v233==(4)) then local v465=0;
while true do if (v465==(1590 -(1589))) then shotData={};
for v616=1 ,projectileCount do local v617=754 -(754);
local v618;
while true do if (v617==0) then v618=nil;
if hitConfirmed then v618=aimPart.Position;
elseif (Settings.missspread>0) then v618=applyMissSpread(aimPart.Position)
else return;
end v617=1;
end if (v617==1) then shotData[v616]={head.Position,v618,(hitConfirmed and aimPart) or nil };
createBulletTrail(muzzlePosition,v618,isTaser)
break;
end end end v465=2;
end if (v465==(0)) then hitConfirmed=rollHitChance()
projectileCount=CurrentTarget:GetAttribute("ProjectileCount") or (1);
v465=1;
end if (v465==2) then ShootEvent:FireServer(shotData)
v233=5;
break;
end end end if (v233==(6)) then if weaponHandle then local v551=0;
local v552;
while true do if (v551==(0)) then v552=weaponHandle:FindFirstChild("ShootSound")
if v552 then local v665=1785 -(1785);
local v666;
while true do if (1==v665) then v666:Play()
Debris:AddItem(v666,1286 -(1284) )
break;
end if (v665==0) then local v708=0;
while true do if (v708==(0)) then v666=v552:Clone()
v666.Parent=weaponHandle;
v708=94 -(93);
end if (1==v708) then v665=1;
break;
end end end end end break;
end end end break;
end if ((5)==v233) then remainingAmmo=currentAmmo-(1);
CurrentTarget:SetAttribute("Local_CurrentAmmo",remainingAmmo)
if  not InputConnection then local v553=0;
local v554;
while true do if (v553==0) then v554=Player:FindFirstChild("PlayerGui")
if v554 then local v667=v554:FindFirstChild("Home")
if v667 then local v692=880 -(880);
local v693;
while true do if (v692==0) then v693=v667:FindFirstChild("hud")
if v693 then local v732=v693:FindFirstChild("BottomRightFrame")
if v732 then local v739=0;
local v740;
while true do if (v739==0) then v740=v732:FindFirstChild("GunFrame")
if v740 then InputConnection=v740:FindFirstChild("BulletsLabel")
end break;
end end end end break;
end end end end break;
end end end if InputConnection then InputConnection.Text=remainingAmmo   .. "/"   .. (CurrentTarget:GetAttribute("MaxAmmo") or (162 -(132)));
end weaponHandle=CurrentTarget:FindFirstChild("Handle")
v233=6;
end if (v233==3) then if  not aimPart then return;
end currentAmmo=CurrentTarget:GetAttribute("Local_CurrentAmmo") or CurrentTarget:GetAttribute("CurrentAmmo") or (445 -(445));
if (currentAmmo<=(0)) then return;
end ShotsFired=currentTime;
isTaser=CurrentTarget:GetAttribute("Projectile")=="Taser";
v233=4;
end if (v233==(1)) then if  not character then return;
end head=character:FindFirstChild("Head")
if  not head then return;
end muzzle=CurrentTarget:FindFirstChild("Muzzle")
muzzlePosition=(muzzle and muzzle.Position) or head.Position;
v233=1397 -(1395);
end if (v233==(0)) then if ( not Settings.autoshoot or  not Settings.enabled or  not CurrentTarget) then return;
end currentTime=os.clock()
fireRate=CurrentTarget:GetAttribute("FireRate") or Settings.autoshootdelay;
if ((currentTime-ShotsFired)<fireRate) then return;
end character=Player.Character;
v233=1;
end end end local PreviousEquippedGun=nil;
RunService.Heartbeat:Connect(function() local v250=0;
local v251;
while true do if (v250==(0)) then v251=0;
while true do if (v251==(1)) then autoShoot()
break;
end if (v251==(353 -(353))) then CurrentTarget=getEquippedGun()
if (CurrentTarget~=PreviousEquippedGun) then local v640=0;
while true do if (v640==(0)) then ShotsFired=0;
PreviousEquippedGun=CurrentTarget;
break;
end end end v251=1975 -(1974);
end end break;
end end end)
-- ===== ESP =====
local function getTeamColor(player) local v253=0;
local team;
while true do local v394=307 -(307);
while true do if (v394==(0)) then if (v253==(810 -(810))) then if (not player or not player.Team) then return Color3.fromRGB(255,255 ,255 )
end team=player.Team;
v253=1;
end if (1==v253) then if (team==GuardsTeam) then return Color3.fromRGB(0,150,255 )
elseif (team==InmatesTeam) then return Color3.fromRGB(1204 -(949) ,150,1383 -(1383) )
elseif (team==CriminalsTeam) then return Color3.fromRGB(1323 -(1068) ,1790 -(1790) ,0 )
end return Color3.fromRGB(200 ,539 -(339) ,200 )
end break;
end end end end local function createESP(player) local v256=0;
local v257;
local v258;
local v259;
local v260;
while true do if (v256==(5)) then v260.Text="0m";
v260.Size=Settings.espTextSize-(1);
v260.Font=1812 -(1810);
v260.Center=true;
v256=351 -(345);
end if (v256==(3)) then v259.Text="100%";
v259.Size=Settings.espTextSize-(452 -(451));
v259.Font=2;
v259.Center=true;
v256=4;
end if (v256==(46 -(46))) then if (not DrawingSupported or (player==Player) or ESPObjects[player]) then return;
end v257={["BoxLines"]={},["NameText"]=nil,["HealthText"]=nil,["DistanceText"]=nil};
for v514=1 ,1994 -(1990)  do local v515=1212 -(1212);
local v516;
while true do if (v515==(1)) then v516.Transparency=1;
v516.Visible=false;
v515=2;
end if (v515==(1170 -(1170))) then v516=Drawing.new("Line")
v516.Thickness=Settings.espBoxThickness;
v515=1;
end if ((2)==v515) then table.insert(v257.BoxLines,v516)
break;
end end end v258=Drawing.new("Text")
v256=1632 -(1631);
end if (v256==6) then v260.Outline=true;
v260.Visible=false;
v257.DistanceText=v260;
ESPObjects[player]=v257;
break;
end if (v256==(1947 -(1946))) then v258.Text=player.Name;
v258.Size=Settings.espTextSize;
v258.Font=260 -(258);
v258.Center=true;
v256=2;
end if (v256==(261 -(257))) then v259.Outline=true;
v259.Visible=false;
v257.HealthText=v259;
v260=Drawing.new("Text")
v256=5;
end if (v256==(1948 -(1946))) then v258.Outline=true;
v258.Visible=false;
v257.NameText=v258;
v259=Drawing.new("Text")
v256=3;
end end end local function removeESP(player) local esp=ESPObjects[player];
if not esp then return;
end for _,line in ipairs(esp.BoxLines) do line:Remove()
end if esp.NameText then esp.NameText:Remove()
end if esp.HealthText then esp.HealthText:Remove()
end if esp.DistanceText then esp.DistanceText:Remove()
end ESPObjects[player]=nil;
end local function updateESP() if ( not DrawingSupported or  not Settings.esp) then local v430=0;
while true do if (v430==0) then for v579,v580 in pairs(ESPObjects) do local v581=0;
while true do if (v581==0) then for v668,v669 in ipairs(v580.BoxLines) do v669.Visible=false;
end v580.NameText.Visible=false;
v581=1668 -(1667);
end if (v581==1) then v580.HealthText.Visible=false;
v580.DistanceText.Visible=false;
break;
end end end return;
end end end local v264=Player.Character;
if  not v264 then return;
end local v265=v264:FindFirstChild("HumanoidRootPart")
if  not v265 then return;
end for v397,v398 in pairs(ESPObjects) do if (v397 and v397.Parent and v397.Character) then if (v397.Team~=Player.Team) then local v556=0;
local v557;
local v558;
local v559;
local v560;
while true do if (v556==(513 -(511))) then if (v558 and v559 and v560 and (v560.Health>(0))) then local v671=(v558.Position-v265.Position).Magnitude;
if (v671<=Settings.espMaxDistance) then local v694=280 -(280);
local v695;
local v696;
local v697;
while true do if (v694==(1)) then v697=true;
for v721,v722 in ipairs(v695) do local v723,v724=Camera:WorldToViewportPoint(v722)
if ( not v724 or (v723.Z<=0)) then v697=false;
break;
end v696[v721]=Vector2.new(v723.X,v723.Y)
end v694=2;
end if (v694==2) then if v697 then local v733=getTeamColor(v397)
if Settings.espShowBox then v398.BoxLines[1].From=v696[1];
v398.BoxLines[1860 -(1859) ].To=v696[2 ];
v398.BoxLines[1].Color=v733;
v398.BoxLines[1].Visible=true;
v398.BoxLines[2 ].From=v696[3];
v398.BoxLines[2 ].To=v696[1754 -(1750) ];
v398.BoxLines[2 ].Color=v733;
v398.BoxLines[2 ].Visible=true;
v398.BoxLines[3].From=v696[1281 -(1280) ];
v398.BoxLines[3].To=v696[3];
v398.BoxLines[3].Color=v733;
v398.BoxLines[593 -(590) ].Visible=true;
v398.BoxLines[4].From=v696[2 ];
v398.BoxLines[4].To=v696[1990 -(1986) ];
v398.BoxLines[4].Color=v733;
v398.BoxLines[4].Visible=true;
else for v776,v777 in ipairs(v398.BoxLines) do v777.Visible=false;
end end if Settings.espShowName then local v764=Camera:WorldToViewportPoint(v559.Position + Vector3.new(1487 -(1487) ,1 ,0 ) )
v398.NameText.Position=Vector2.new(v764.X,v764.Y)
v398.NameText.Color=v733;
v398.NameText.Visible=true;
else v398.NameText.Visible=false;
end if Settings.espShowHealth then local v769=0;
local v770;
local v771;
while true do if (v769==(404 -(403))) then v398.HealthText.Position=Vector2.new(v771.X,v771.Y)
v398.HealthText.Text=v770   .. "%";
v769=2;
end if (v769==(219 -(217))) then if (v770>75) then v398.HealthText.Color=Color3.fromRGB(0 ,255,0 )
elseif (v770>(50)) then v398.HealthText.Color=Color3.fromRGB(255,639 -(384) ,480 -(480) )
elseif (v770>25) then v398.HealthText.Color=Color3.fromRGB(552 -(297) ,165,0)
else v398.HealthText.Color=Color3.fromRGB(255 ,861 -(861) ,1795 -(1795) )
end v398.HealthText.Visible=true;
break;
end if (v769==(1563 -(1563))) then local v784=0;
while true do if (v784==1) then v769=1;
break;
end if (v784==(0)) then v770=math.floor((v560.Health/v560.MaxHealth) * (100) )
v771=Camera:WorldToViewportPoint(v559.Position + Vector3.new(843 -(843) ,0.5,1294 -(1294) ) )
v784=1;
end end end end else v398.HealthText.Visible=false;
end if Settings.espShowDistance then local v773=971 -(971);
local v774;
while true do if (v773==(1806 -(1805))) then v398.DistanceText.Text=math.floor(v671)   .. "m";
v398.DistanceText.Color=v733;
v773=2;
end if (v773==(1920 -(1918))) then v398.DistanceText.Visible=true;
break;
end if (0==v773) then v774=(v696[3 ] + v696[4])/(2);
v398.DistanceText.Position=Vector2.new(v774.X,v774.Y + 5 )
v773=1;
end end else v398.DistanceText.Visible=false;
end else local v734=0;
local v735;
while true do if (v734==(0)) then v735=0;
while true do if (v735==(0)) then for v793,v794 in ipairs(v398.BoxLines) do v794.Visible=false;
end v398.NameText.Visible=false;
v735=1;
end if (v735==(110 -(109))) then v398.HealthText.Visible=false;
v398.DistanceText.Visible=false;
break;
end end break;
end end end break;
end if ((1921 -(1921))==v694) then v695={v558.Position + Vector3.new( -(2),1354 -(1351) ,0) ,v558.Position + Vector3.new(2 ,3 ,0) ,v558.Position + Vector3.new( -(245 -(243)), -(3),198 -(198) ) ,v558.Position + Vector3.new(2, -3,0 ) };
v696={};
v694=1;
end end else local v698=0;
while true do if (v698==(0)) then for v726,v727 in ipairs(v398.BoxLines) do v727.Visible=false;
end v398.NameText.Visible=false;
v698=1;
end if (v698==(1)) then v398.HealthText.Visible=false;
v398.DistanceText.Visible=false;
break;
end end end else for v679,v680 in ipairs(v398.BoxLines) do v680.Visible=false;
end v398.NameText.Visible=false;
v398.HealthText.Visible=false;
v398.DistanceText.Visible=false;
end break;
end if (v556==0) then v557=v397.Character;
v558=v557:FindFirstChild("HumanoidRootPart")
v556=62 -(61);
end if (v556==1) then v559=v557:FindFirstChild("Head")
v560=v557:FindFirstChildOfClass("Humanoid")
v556=925 -(923);
end end else local v561=0;
local v562;
while true do if (v561==(0)) then v562=0;
while true do if (v562==(1)) then v398.HealthText.Visible=false;
v398.DistanceText.Visible=false;
break;
end if (v562==(685 -(685))) then for v699,v700 in ipairs(v398.BoxLines) do v700.Visible=false;
end v398.NameText.Visible=false;
v562=1;
end end break;
end end end else local v491=1999 -(1999);
while true do if (1==v491) then v398.HealthText.Visible=false;
v398.DistanceText.Visible=false;
break;
end if (v491==0) then for v623,v624 in ipairs(v398.BoxLines) do v624.Visible=false;
end v398.NameText.Visible=false;
v491=1;
end end end end end for v266,v267 in ipairs(Players:GetPlayers()) do if (v267~=Player) then local v431=0;
while true do if (v431==(0)) then createESP(v267)
v267.CharacterAdded:Connect(function() task.wait(0.5)
createESP(v267)
end)
break;
end end end end Players.PlayerAdded:Connect(function(v268) v268.CharacterAdded:Connect(function() task.wait(0.5 )
createESP(v268)
end)
end)
Players.PlayerRemoving:Connect(function(v269) removeESP(v269)
end)
local function updateFOV() if  not FOVCircle then return;
end pcall(function() local v399=0;
local v400;
local v401;
local v402;
local v403;
local v404;
while true do if (v399==1) then v402=nil;
v403=nil;
v399=1133 -(1131);
end if (v399==(2)) then v404=nil;
while true do if (v400==(214 -(214))) then v401=UserInputService:GetLastInputType()
v402=(v401==Enum.UserInputType.Touch) or (UserInputService.MouseBehavior==Enum.MouseBehavior.LockCenter);
v400=1;
end if (v400==1) then v403=nil;
if v402 then local v657=0;
local v658;
while true do if (v657==(65 -(65))) then v658=Camera.ViewportSize;
v403=Vector2.new(v658.X/(146 -(144)) ,v658.Y/2 )
break;
end end else v403=UserInputService:GetMouseLocation()
end v400=200 -(198);
end if (v400==2) then FOVCircle.Position=v403;
FOVCircle.Radius=Settings.fov;
v400=3;
end if (v400==(3)) then FOVCircle.Visible=Settings.showfov and Settings.enabled;
v404=getSilentAimTarget()
v400=556 -(552);
end if (v400==(4)) then if v404 then FOVCircle.Color=Color3.fromRGB(255 ,255 ,255 )
else FOVCircle.Color=Color3.fromRGB(255 ,255 ,255)
end break;
end end break;
end if (v399==0) then v400=0;
v401=nil;
v399=749 -(748);
end end end)
end RunService.RenderStepped:Connect(function() updateESP()
updateFOV()
end)
local AutoFarmSettings={["Enabled"]=false,["DiscreteMode"]=false,["AutoDetect"]=true,["DelayBetweenItems"]=0.15,["ShowLogs"]=true,["ReturnToOriginal"]=true};
local WeaponLocations={["MP5_Armory"]=CFrame.new(822,805 -(707) ,3078 -(861) ),["Remington 870_Armory"]=CFrame.new(822,1108 -(1010) ,2217 ),["Sniper_Armory"]=CFrame.new(830 ,98 ,2220 ),["Revolver_Armory"]=CFrame.new(830,98,2530 -(310) ),["M4A1_Armory"]=CFrame.new(838,98,2223 ),["Shield_Armory"]=CFrame.new(2185 -(1347) ,98,2223),["AK-47_Criminal"]=CFrame.new( -(1463 -(538)),1060 -(968) ,2042 ),["Remington 870_Criminal"]=CFrame.new( -(1709 -(784)),92 ,2042),["Sniper_Criminal"]=CFrame.new( -(918),92,2036 ),["Revolver_Criminal"]=CFrame.new( -(918),1183 -(1091) ,2995 -(959) ),["FAL_Criminal"]=CFrame.new( -(903),92,2047)};
local DetectedWeapons={};
local WeaponList={};
local AutoFarmRunning=false;
local OriginalCFrame=nil;
local InteractWithItem;
local WeaponGivers;
pcall(function() InteractWithItem=ReplicatedStorage:WaitForChild("Remotes",5 ):WaitForChild("InteractWithItem",5 )
end)
pcall(function() WeaponGivers=Workspace:WaitForChild("Prison_ITEMS",5):WaitForChild("giver",1054 -(1049) )
end)
-- ===== Auto Farm =====
-- Conservative readability pass: Auto Farm identifiers only; control-flow preserved.
local function resetMovement(rootPart) local v271=0;
local v272;
while true do if (v271==(878 -(878))) then v272=0;
while true do if (v272==(1)) then if rootPart:FindFirstChild("BodyVelocity") then rootPart.BodyVelocity:Destroy()
end break;
end if (v272==0) then rootPart.AssemblyLinearVelocity=Vector3.zero;
rootPart.AssemblyAngularVelocity=Vector3.zero;
v272=474 -(473);
end end break;
end end end local function teleportToWeapon(weaponKey) if  not AutoFarmSettings.DiscreteMode then return false;
end local v274=Player.Character;
if  not v274 then return false;
end local rootPart=v274:FindFirstChild("HumanoidRootPart")
if  not rootPart then return false;
end if  not OriginalCFrame then OriginalCFrame=rootPart.CFrame;
end local weaponCFrame=WeaponLocations[weaponKey];
if  not weaponCFrame then return false;
end resetMovement(rootPart)
rootPart.CFrame=weaponCFrame;
task.wait(0.15)
return true;
end local function returnToStart() local v278=0;
local v279;
local v280;
local v281;
while true do if (v278==0) then v279=0;
v280=nil;
v278=1;
end if (v278==1) then v281=nil;
while true do if (v279==(1014 -(1011))) then v281.CFrame=OriginalCFrame;
OriginalCFrame=nil;
break;
end if ((0)==v279) then if ( not AutoFarmSettings.ReturnToOriginal or  not OriginalCFrame) then return;
end v280=Player.Character;
v279=1;
end if (v279==(1058 -(1056))) then if  not v281 then return;
end resetMovement(v281)
v279=3;
end if (v279==(1)) then if  not v280 then return;
end v281=v280:FindFirstChild("HumanoidRootPart")
v279=2;
end end break;
end end end local function hasWeapon(weaponName) local v283=0;
local v284;
local v285;
while true do if (v283==2) then if v285 then for v590,v591 in ipairs(v285:GetChildren()) do if (v591:IsA("Tool") and (v591.Name==weaponName)) then return true;
end end end return false;
end if (v283==1) then for v517,v518 in ipairs(v284:GetChildren()) do if (v518:IsA("Tool") and (v518.Name==weaponName)) then return true;
end end v285=Player.Backpack;
v283=2;
end if (v283==(0)) then local v493=0;
while true do if (v493==(0)) then v284=Player.Character;
if  not v284 then return false;
end v493=1;
end if (v493==(1)) then v283=1;
break;
end end end end end local function getWeaponLocation(giver) local v287=0;
local v288;
while true do if (v287==0) then v288=giver:GetPivot().Position;
if (v288.X>(2120 -(1420))) then return "Armory";
elseif (v288.X< -(2757 -(1957))) then return "Criminal";
else return "Unknown";
end break;
end end end local function detectWeapons() WeaponList={};
if not WeaponGivers then
    pcall(function()
        WeaponGivers = Workspace:WaitForChild("Prison_ITEMS", 10):WaitForChild("giver", 10)
    end)
end
if  not WeaponGivers then local v433=1939 -(1939);
while true do if (0==v433) then warn("[ERROR] Prison_ITEMS.giver not encontrado!")
return 1517 -(1517);
end end end local v289={};
for v405,v406 in ipairs(WeaponGivers:GetChildren()) do if (v406:IsA("Model") or v406:IsA("Folder")) then local v495=v406.Name;
local v496=nil;
for v519,v520 in ipairs(v406:GetDescendants()) do if (v520.Name:match("Meshes/") or v520:IsA("MeshPart") or v520:IsA("Part")) then v496=v520;
break;
end end if v496 then local v563=1015 -(1015);
local v564;
local v565;
while true do if ((1)==v563) then v289[v495]=v289[v495] + 1;
v565=v495   .. "_"   .. v564;
v563=2;
end if ((0)==v563) then v564=getWeaponLocation(v406)
if  not v289[v495] then v289[v495]=0;
end v563=1;
end if (v563==2) then table.insert(WeaponList,{["name"]=v495,["displayName"]=v495   .. (((v564~="Unknown") and (" ("   .. v564   .. ")")) or "") ,["uniqueKey"]=v565,["folder"]=v406,["mesh"]=v496,["area"]=v564})
DetectedWeapons[v565]=true;
break;
end end end end end return  #WeaponList;
end -- ===== Auto Farm: Weapon Collection =====
local function collectWeapon(weaponData) local v291=0;
local v292;
local v293;
local v294;
local v295;
local v296;
while true do if (v291==2) then v294=weaponData.mesh;
if AutoFarmSettings.DiscreteMode then teleportToWeapon(v293)
end v291=3;
end if (0==v291) then if  not AutoFarmSettings.Enabled then return false; end
if not InteractWithItem then
    pcall(function()
        InteractWithItem = ReplicatedStorage:WaitForChild("Remotes", 10):WaitForChild("InteractWithItem", 10)
    end)
end
if  not InteractWithItem then return false;
end v291=506 -(505);
end if (v291==(3)) then v295=3;
v296=false;
v291=4;
end if (v291==(671 -(670))) then v292=weaponData.name;
v293=weaponData.uniqueKey;
v291=47 -(45);
end if (4==v291) then for v521=1 ,v295 do local v522,v523=pcall(function() local v566={[1 ]=v294};
return InteractWithItem:InvokeServer(unpack(v566))
end)
if v522 then task.wait(1801.1 -(1801) )
if hasWeapon(v292) then v296=true;
break;
end end if ( not v296 and (v521<v295)) then task.wait(0.1 )
end end return v296;
end end end function AF_StartFarm() local v297=1404 -(1404);
local v298;
local v299;
local v300;
while true do if ((3)==v297) then AutoFarmRunning=false;
return v299;
end if (v297==(1)) then OriginalCFrame=nil;
v298=tick()
v299={["attempted"]=133 -(133) ,["collected"]=0 ,["skipped"]=0,["failed"]=0 };
v297=2;
end if (v297==(0)) then local v500=0;
while true do if (v500==(1)) then AutoFarmRunning=true;
v297=1;
break;
end if (v500==0) then if AutoFarmRunning then print("[ERROR] Farm is already running!")
return;
end if ( #WeaponList==0) then local v644=0;
while true do if (v644==(557 -(557))) then detectWeapons()
if ( #WeaponList==(0)) then local v709=1941 -(1941);
while true do if (v709==(0)) then print("[ERROR] No weapon found!")
return;
end end end break;
end end end v500=1149 -(1148);
end end end if (v297==(2)) then for v524,v525 in ipairs(WeaponList) do if  not AutoFarmSettings.Enabled then break;
end local v526=v525.uniqueKey;
if DetectedWeapons[v526] then v299.attempted=v299.attempted + 1;
local v594=collectWeapon(v525)
if v594 then v299.collected=v299.collected + 1;
else v299.failed=v299.failed + (1);
end task.wait(AutoFarmSettings.DelayBetweenItems)
else v299.skipped=v299.skipped + (1342 -(1341));
end end if AutoFarmSettings.DiscreteMode then returnToStart()
end v300=math.floor((tick() -v298) * (1000) )/(1000);
v297=3;
end end end task.delay(2,function() if AutoFarmSettings.AutoDetect then detectWeapons()
end end)

-- ===== Invisible / Deep Desync Core =====
-- นำเฉพาะ logic จาก INV.txt มาใช้ โดยไม่สร้าง GUI แยกของต้นฉบับ
local DeepDesyncEnabled = false
local DeepDesyncConnections = {}
local DeepDesyncBound = false
local DeepDesyncBindName = "ZeroHubInvisibleRestore"
local DeepDesyncReportedY = nil
local DeepDesyncGroundCache = {x = 0, z = 0, y = nil, at = 0}
local DeepDesyncState = {real = nil, vel = nil, ang = nil, fakePos = nil, spoofed = false, lockXZ = nil}
local DeepDesyncConfig = {Depth = 5, SafeMargin = 30, MaxSinkSpeed = 200, FollowHorizontal = true}
local DeepDesyncRayParams = RaycastParams.new()
DeepDesyncRayParams.FilterType = Enum.RaycastFilterType.Exclude
DeepDesyncRayParams.IgnoreWater = true

local function deepDesyncFindRoot(character)
    character = character or LocalPlayer.Character
    if not character then return nil, nil end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = (humanoid and humanoid.RootPart) or character:FindFirstChild("HumanoidRootPart")
    if root and root:IsA("BasePart") then return root, humanoid end
    return nil, humanoid
end

local function deepDesyncUsableRoot()
    local character = LocalPlayer.Character
    local root, humanoid = deepDesyncFindRoot(character)
    if not root or not humanoid or humanoid.Health <= 0 or humanoid.SeatPart then return nil end
    return root, character
end

local function deepDesyncSurfaceY(x, z, fromY, character)
    local now = os.clock()
    local dx, dz = x - DeepDesyncGroundCache.x, z - DeepDesyncGroundCache.z
    if DeepDesyncGroundCache.at > 0 and (dx * dx + dz * dz) < 36 and now - DeepDesyncGroundCache.at < 0.2 then
        return DeepDesyncGroundCache.y
    end
    DeepDesyncRayParams.FilterDescendantsInstances = {character}
    local ok, hit = pcall(function()
        return Workspace:Raycast(Vector3.new(x, fromY, z), Vector3.new(0, -4000, 0), DeepDesyncRayParams)
    end)
    local y = (ok and hit) and hit.Position.Y or nil
    DeepDesyncGroundCache.x, DeepDesyncGroundCache.z = x, z
    DeepDesyncGroundCache.y, DeepDesyncGroundCache.at = y, now
    return y
end

local function deepDesyncTargetY(realPosition, character)
    local surface = deepDesyncSurfaceY(realPosition.X, realPosition.Z, realPosition.Y, character)
    local desired = (surface or realPosition.Y) - DeepDesyncConfig.Depth
    local destroyAt = Workspace.FallenPartsDestroyHeight
    if destroyAt ~= destroyAt or destroyAt == math.huge or destroyAt == -math.huge then destroyAt = -500 end
    return math.max(desired, destroyAt + DeepDesyncConfig.SafeMargin)
end

local function deepDesyncApproach(current, target, maxDelta)
    local delta = target - current
    if delta > maxDelta then return current + maxDelta end
    if delta < -maxDelta then return current - maxDelta end
    return target
end

local function deepDesyncRestore()
    if not DeepDesyncState.spoofed or not DeepDesyncState.real then
        DeepDesyncState.spoofed = false
        return
    end
    local root = deepDesyncFindRoot()
    DeepDesyncState.spoofed = false
    if root then
        root.CFrame = DeepDesyncState.real
        root.AssemblyLinearVelocity = DeepDesyncState.vel or Vector3.zero
        root.AssemblyAngularVelocity = DeepDesyncState.ang or Vector3.zero
    end
end

local function deepDesyncPunch()
    local root = deepDesyncFindRoot()
    if not root or not DeepDesyncState.real or DeepDesyncReportedY == nil then return end
    local realCF = DeepDesyncState.real
    local x, z
    if DeepDesyncConfig.FollowHorizontal then
        x, z = realCF.X, realCF.Z
    else
        if not DeepDesyncState.lockXZ then DeepDesyncState.lockXZ = Vector3.new(realCF.X, 0, realCF.Z) end
        x, z = DeepDesyncState.lockXZ.X, DeepDesyncState.lockXZ.Z
    end
    local fake = CFrame.new(x, DeepDesyncReportedY, z) * realCF.Rotation
    root.CFrame = fake
    root.AssemblyLinearVelocity = DeepDesyncState.vel or Vector3.zero
    root.AssemblyAngularVelocity = DeepDesyncState.ang or Vector3.zero
    if typeof(sethiddenproperty) == "function" then pcall(sethiddenproperty, root, "NetworkIsSleeping", false) end
    DeepDesyncState.fakePos, DeepDesyncState.spoofed = fake.Position, true
end

local function deepDesyncAdvance(dt)
    local root, character = deepDesyncUsableRoot()
    if not root then
        if DeepDesyncState.spoofed then deepDesyncRestore() end
        DeepDesyncReportedY, DeepDesyncState.lockXZ = nil, nil
        DeepDesyncGroundCache.at = 0
        return false
    end
    local position = root.Position
    local stillFake = DeepDesyncState.spoofed and DeepDesyncState.fakePos and (position - DeepDesyncState.fakePos).Magnitude < 8
    if not stillFake then
        DeepDesyncState.real = root.CFrame
        DeepDesyncState.vel = root.AssemblyLinearVelocity
        DeepDesyncState.ang = root.AssemblyAngularVelocity
    end
    if not DeepDesyncState.real then return false end
    dt = math.clamp(dt or 1 / 60, 0, 0.1)
    DeepDesyncReportedY = DeepDesyncReportedY or DeepDesyncState.real.Y
    local target = deepDesyncTargetY(DeepDesyncState.real.Position, character)
    if DeepDesyncConfig.MaxSinkSpeed <= 0 then
        DeepDesyncReportedY = target
    else
        DeepDesyncReportedY = deepDesyncApproach(DeepDesyncReportedY, target, DeepDesyncConfig.MaxSinkSpeed * dt)
    end
    return true
end

local function deepDesyncPostSimulation(dt)
    if not DeepDesyncEnabled then return end
    if not deepDesyncAdvance(dt) then return end
    deepDesyncPunch()
    task.defer(function()
        if DeepDesyncEnabled and DeepDesyncState.spoofed then deepDesyncPunch() end
    end)
end

local function deepDesyncPreRender()
    if DeepDesyncEnabled then deepDesyncRestore() end
end

local function deepDesyncResetState()
    DeepDesyncReportedY = nil
    DeepDesyncState = {real = nil, vel = nil, ang = nil, fakePos = nil, spoofed = false, lockXZ = nil}
    DeepDesyncGroundCache.at = 0
end

local function setDeepDesyncEnabled(enabled)
    enabled = enabled == true
    if enabled == DeepDesyncEnabled then return end
    DeepDesyncEnabled = enabled
    if not enabled then
        deepDesyncRestore()
        for _, connection in ipairs(DeepDesyncConnections) do connection:Disconnect() end
        table.clear(DeepDesyncConnections)
        if DeepDesyncBound then pcall(function() RunService:UnbindFromRenderStep(DeepDesyncBindName) end) end
        DeepDesyncBound = false
        deepDesyncResetState()
        return
    end
    local postSimulation = RunService.PostSimulation or RunService.Heartbeat
    DeepDesyncConnections[#DeepDesyncConnections + 1] = postSimulation:Connect(deepDesyncPostSimulation)
    local bindOk = pcall(function()
        RunService:BindToRenderStep(DeepDesyncBindName, Enum.RenderPriority.First.Value, deepDesyncPreRender)
        DeepDesyncBound = true
    end)
    if not bindOk then
        local preRender = RunService.PreRender or RunService.RenderStepped
        DeepDesyncConnections[#DeepDesyncConnections + 1] = preRender:Connect(deepDesyncPreRender)
    end
    DeepDesyncConnections[#DeepDesyncConnections + 1] = LocalPlayer.CharacterAdded:Connect(deepDesyncResetState)
end

-- ===== Other Visual Settings =====
local Lighting = game:GetService("Lighting")
local NoFogEnabled = false
local AlwaysMorningEnabled = false
local FullBrightEnabled = false
local LightingConnection
local OriginalFogStart = Lighting.FogStart
local OriginalFogEnd = Lighting.FogEnd
local OriginalClockTime = Lighting.ClockTime
local OriginalAmbient = Lighting.Ambient
local OriginalOutdoorAmbient = Lighting.OutdoorAmbient
local OriginalBrightness = Lighting.Brightness
local OriginalGlobalShadows = Lighting.GlobalShadows
local OriginalAtmosphere = {}

local function refreshOtherVisuals()
    if NoFogEnabled then
        Lighting.FogStart = 0
        Lighting.FogEnd = 1000000
        for _, object in ipairs(Lighting:GetChildren()) do
            if object:IsA("Atmosphere") then
                if not OriginalAtmosphere[object] then
                    OriginalAtmosphere[object] = {
                        Density = object.Density,
                        Haze = object.Haze,
                        Glare = object.Glare,
                    }
                end
                object.Density = 0
                object.Haze = 0
                object.Glare = 0
            end
        end
    end
    if AlwaysMorningEnabled then
        Lighting.ClockTime = 8
    end
    if FullBrightEnabled then
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
        Lighting.Brightness = 3
        Lighting.GlobalShadows = false
    end
end

local function restoreOtherVisuals()
    if LightingConnection then
        LightingConnection:Disconnect()
        LightingConnection = nil
    end
    Lighting.FogStart = OriginalFogStart
    Lighting.FogEnd = OriginalFogEnd
    Lighting.ClockTime = OriginalClockTime
    Lighting.Ambient = OriginalAmbient
    Lighting.OutdoorAmbient = OriginalOutdoorAmbient
    Lighting.Brightness = OriginalBrightness
    Lighting.GlobalShadows = OriginalGlobalShadows
    for atmosphere, values in pairs(OriginalAtmosphere) do
        if atmosphere and atmosphere.Parent then
            atmosphere.Density = values.Density
            atmosphere.Haze = values.Haze
            atmosphere.Glare = values.Glare
        end
        OriginalAtmosphere[atmosphere] = nil
    end
end

local function updateOtherVisualConnection()
    if NoFogEnabled or AlwaysMorningEnabled or FullBrightEnabled then
        if not LightingConnection then
            LightingConnection = RunService.Heartbeat:Connect(refreshOtherVisuals)
        end
        refreshOtherVisuals()
    elseif LightingConnection then
        restoreOtherVisuals()
    end
end

local function setNoFogEnabled(enabled)
    NoFogEnabled = enabled == true
    updateOtherVisualConnection()
end

local function setAlwaysMorningEnabled(enabled)
    AlwaysMorningEnabled = enabled == true
    updateOtherVisualConnection()
end

local function setFullBrightEnabled(enabled)
    FullBrightEnabled = enabled == true
    updateOtherVisualConnection()
end

-- ===== Noclip =====
-- ปิดการชนเฉพาะชิ้นส่วนของตัวละคร และคืนค่าเดิมเมื่อปิดใช้งาน
local NoclipEnabled = false
local NoclipOriginalCollision = setmetatable({}, { __mode = "k" })

local function restoreNoclipCollision()
    for part, originalCanCollide in pairs(NoclipOriginalCollision) do
        if part and part.Parent then
            pcall(function()
                part.CanCollide = originalCanCollide
            end)
        end
        NoclipOriginalCollision[part] = nil
    end
end

local function updateNoclip()
    if not NoclipEnabled then
        return
    end

    local character = LocalPlayer.Character
    if not character then
        return
    end

    for _, descendant in ipairs(character:GetDescendants()) do
        if descendant:IsA("BasePart") then
            if NoclipOriginalCollision[descendant] == nil then
                NoclipOriginalCollision[descendant] = descendant.CanCollide
            end
            descendant.CanCollide = false
        end
    end
end

RunService.Stepped:Connect(updateNoclip)
LocalPlayer.CharacterAdded:Connect(function()
    if NoclipEnabled then
        task.wait(0.25)
        updateNoclip()
    end
end)

local function setNoclipEnabled(enabled)
    NoclipEnabled = enabled == true
    if not NoclipEnabled then
        restoreNoclipCollision()
    else
        updateNoclip()
    end
end


-- Tool สำหรับแตะ/คลิกตำแหน่งบนพื้นแล้ววาร์ปไปยังจุดนั้น
-- ใช้ Tool.Activated เพื่อรองรับการแตะบนมือถือและคลิกบน PC
local function createClickTeleportTool()
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack") or LocalPlayer:WaitForChild("Backpack")
    local character = LocalPlayer.Character
    for _, container in ipairs({backpack, character}) do
        if container then
            local oldTool = container:FindFirstChild("วาร์ปไปจุดที่คลิก")
            if oldTool and oldTool:IsA("Tool") then
                oldTool:Destroy()
            end
        end
    end

    local tool = Instance.new("Tool")
    tool.Name = "วาร์ปไปจุดที่คลิก"
    tool.ToolTip = "เลือกไอเทมนี้ แล้วแตะ/คลิกจุดที่ต้องการวาร์ปไป"
    tool.RequiresHandle = false
    tool.CanBeDropped = false

    local mouse = LocalPlayer:GetMouse()
    local busy = false
    tool.Activated:Connect(function()
        if busy or tool.Parent ~= LocalPlayer.Character then return end
        busy = true
        local ok, err = pcall(function()
            local currentCharacter = LocalPlayer.Character
            local root = currentCharacter and currentCharacter:FindFirstChild("HumanoidRootPart")
            local humanoid = currentCharacter and currentCharacter:FindFirstChildOfClass("Humanoid")
            if not root or not humanoid or humanoid.Health <= 0 then return end

            local hit = mouse.Hit
            if not hit then return end
            local destination = hit.Position + Vector3.new(0, 3, 0)
            currentCharacter:PivotTo(CFrame.new(destination) * (root.CFrame - root.Position))
        end)
        if not ok then warn("[VOID] Click Teleport Tool: " .. tostring(err)) end
        task.wait(0.15)
        busy = false
    end)

    tool.Parent = backpack
end


-- ===== Teleport Locations =====
local TeleportLocations = {
    {name = "ฐานโจร", position = Vector3.new(-981.9, 94.1, 1949.3)},
    {name = "ข้างนอกคุก", position = Vector3.new(716.3, 57.2, 1636.9)},
    {name = "ดาดฟ้า", position = Vector3.new(919.3, 132.0, 2244.1)},
    {name = "ห้องครัว", position = Vector3.new(868.3, 102.3, 2239.7)},
    {name = "ในสถานีตำรวจ", position = Vector3.new(808.1, 100.4, 2257.3)},
}

local function teleportToLocation(location)
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not humanoid or humanoid.Health <= 0 or not root then
        Library:Notify({["Title"] = "เทเลพอร์ตไม่สำเร็จ", ["Description"] = "ไม่พบตัวละครที่ยังมีชีวิต", ["Time"] = 3})
        return
    end
    local ok = pcall(function()
        character:PivotTo(CFrame.new(location.position + Vector3.new(0, 3, 0)))
    end)
    Library:Notify({
        ["Title"] = ok and "เทเลพอร์ตสำเร็จ" or "เทเลพอร์ตไม่สำเร็จ",
        ["Description"] = ok and ("ไปยัง " .. location.name .. " แล้ว") or "ไม่สามารถย้ายตำแหน่งได้",
        ["Time"] = 2,
    })
end

local AutoTeleportOutsideEnabled = false
local AutoTeleportOutsideConnection
local AutoTeleportOutsideCharacterConnection
local LastAutoTeleportOutside = 0
local AutoTeleportOutsideSkipNextCharacter = false

local function attemptAutoTeleportOutside()
    if not AutoTeleportOutsideEnabled or LocalPlayer.Team ~= InmatesTeam then return end
    if os.clock() - LastAutoTeleportOutside < 2 then return end
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local outsideLocation = TeleportLocations[2]
    if not character or not humanoid or humanoid.Health <= 0 or not root or not outsideLocation then return end
    if (root.Position - outsideLocation.position).Magnitude < 80 then return end
    LastAutoTeleportOutside = os.clock()
    local ok = pcall(function()
        character:PivotTo(CFrame.new(outsideLocation.position + Vector3.new(0, 3, 0)))
    end)
    if ok then
        -- รีตัวละครหลังวาร์ปประมาณ 1 วินาที และข้ามการวาร์ปซ้ำในรอบเกิดใหม่นี้
        AutoTeleportOutsideSkipNextCharacter = true
        Library:Notify({["Title"] = "วาร์ปออกนอกคุกอัตโนมัติ", ["Description"] = "ย้ายออกนอกคุกแล้ว กำลังรีตัวใน 1 วินาที", ["Time"] = 3})
        local escapedCharacter = character
        task.delay(1, function()
            if not AutoTeleportOutsideEnabled or LocalPlayer.Character ~= escapedCharacter then return end
            local escapedHumanoid = escapedCharacter:FindFirstChildOfClass("Humanoid")
            if escapedHumanoid and escapedHumanoid.Health > 0 then
                pcall(function() escapedHumanoid.Health = 0 end)
            end
        end)
    end
end

local function setAutoTeleportOutsideEnabled(enabled)
    AutoTeleportOutsideEnabled = enabled == true
    if not AutoTeleportOutsideEnabled then
        AutoTeleportOutsideSkipNextCharacter = false
    end
    if AutoTeleportOutsideConnection then
        AutoTeleportOutsideConnection:Disconnect()
        AutoTeleportOutsideConnection = nil
    end
    if AutoTeleportOutsideCharacterConnection then
        AutoTeleportOutsideCharacterConnection:Disconnect()
        AutoTeleportOutsideCharacterConnection = nil
    end
    if AutoTeleportOutsideEnabled then
        AutoTeleportOutsideConnection = RunService.Heartbeat:Connect(attemptAutoTeleportOutside)
        AutoTeleportOutsideCharacterConnection = LocalPlayer.CharacterAdded:Connect(function()
            task.wait(0.5)
            if AutoTeleportOutsideSkipNextCharacter then
                AutoTeleportOutsideSkipNextCharacter = false
                return
            end
            attemptAutoTeleportOutside()
        end)
        task.defer(attemptAutoTeleportOutside)
    end
end

local UI_SOURCE = [==[-- VOID (New UI) — UI only: ผูกระบบเกมผ่านตาราง Handlers
-- UI prototype only: no gameplay logic is connected.
-- ปรับปรุง: ระบบคอมโพเนนต์ (Toggle/Slider/Dropdown/Button), ค้นหา, แจ้งเตือน, แคชหน้า,
--          ลากแยกจากคลิก, ล้าง connection ตอนปิด, ปรับขนาดตามหน้าจอ

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

-- ล้างของเดิมถ้ารันซ้ำ
if _G.ZeroHubUIUnload then
    pcall(_G.ZeroHubUIUnload)
end

local function getParent()
    local p = CoreGui
    pcall(function()
        if gethui then p = gethui() end
    end)
    return p
end

---------------------------------------------------------------------
-- THEME / HELPERS
---------------------------------------------------------------------
local THEME = {
    panel      = Color3.fromRGB(18, 19, 24),
    panelSoft  = Color3.fromRGB(25, 26, 32),
    card       = Color3.fromRGB(31, 32, 40),
    accent     = Color3.fromRGB(105, 155, 255),
    accentSoft = Color3.fromRGB(55, 78, 125),
    white      = Color3.fromRGB(245, 247, 255),
    muted      = Color3.fromRGB(155, 160, 175),
    border     = Color3.fromRGB(90, 94, 110),
    off        = Color3.fromRGB(57, 59, 70),
    black      = Color3.fromRGB(0, 0, 0),
}

local connections = {}
local function connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(connections, c)
    return c
end

local function create(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props) do
        inst[k] = v
    end
    if parent then inst.Parent = parent end
    return inst
end

local function corner(p, r)
    return create("UICorner", {CornerRadius = UDim.new(0, r)}, p)
end

local function stroke(p, color, thickness, transparency)
    return create("UIStroke", {
        Color = color,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, p)
end

local function padding(p, l, t, r, b)
    return create("UIPadding", {
        PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t),
        PaddingRight = UDim.new(0, r), PaddingBottom = UDim.new(0, b),
    }, p)
end

local function tween(inst, time, props, style, dir)
    local tw = TweenService:Create(inst, TweenInfo.new(
        time, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function label(parent, text, size, color, font)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or THEME.white,
        TextSize = size or 14,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
end

local function fire(callback, ...)
    if type(callback) ~= "function" then return end
    local args = table.pack(...)
    task.spawn(function()
        local ok, err = pcall(callback, table.unpack(args, 1, args.n))
        if not ok then warn("[NewUI] callback error: " .. tostring(err)) end
    end)
end

-- คำนวณตำแหน่งที่ถูกจำกัดให้อยู่ในจอ (คิดจาก Size/AnchorPoint/UIScale โดยตรง)
local function clampedPosition(target, pos)
    local g = target:FindFirstAncestorOfClass("ScreenGui")
    if not g then return pos end
    local vp = g.AbsoluteSize
    local us = target:FindFirstChildOfClass("UIScale")
    local sc = us and us.Scale or 1
    local w = target.Size.X.Offset * sc
    local h = target.Size.Y.Offset * sc
    local a = target.AnchorPoint
    local px = vp.X * pos.X.Scale + pos.X.Offset
    local py = vp.Y * pos.Y.Scale + pos.Y.Offset
    local minX, maxX = a.X * w, vp.X - (1 - a.X) * w
    local minY, maxY = a.Y * h, vp.Y - (1 - a.Y) * h
    if maxX < minX then minX = (minX + maxX) / 2; maxX = minX end
    if maxY < minY then minY = (minY + maxY) / 2; maxY = minY end
    local cx = math.clamp(px, minX, maxX)
    local cy = math.clamp(py, minY, maxY)
    return UDim2.new(pos.X.Scale, pos.X.Offset + (cx - px), pos.Y.Scale, pos.Y.Offset + (cy - py))
end

local function reclamp(target)
    target.Position = clampedPosition(target, target.Position)
end

-- ลากได้ + แยก "ลาก" ออกจาก "คลิก" (ขยับเกิน 6px ถือว่าลาก)
local function makeDraggable(handle, target)
    local dragging, moved = false, false
    local dragStart, startPos
    connect(handle.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging, moved = true, false
            dragStart, startPos = input.Position, target.Position
            local endConn
            endConn = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    endConn:Disconnect()
                end
            end)
        end
    end)
    connect(UserInputService.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            if d.Magnitude > 6 then moved = true end
            if moved then
                target.Position = clampedPosition(target, UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + d.X,
                    startPos.Y.Scale, startPos.Y.Offset + d.Y))
            end
        end
    end)
    return function() return moved end
end

---------------------------------------------------------------------
-- ROOT GUI
---------------------------------------------------------------------
local gui = create("ScreenGui", {
    Name = "ZeroHubUI",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 100,
}, getParent())

local animationsEnabled = true
local visible = true
local visibleToken = 0
local normalScale = 1
local userScale = 1
local menuKey = Enum.KeyCode.RightShift   -- ปุ่มลัดเปิด/ปิดเมนู (เปลี่ยนได้จากแท็บ "อื่น ๆ")
local keybindListening = false           -- กำลังรอรับปุ่มใหม่อยู่หรือไม่

---------------------------------------------------------------------
-- TOGGLE BUTTON (ปุ่มลอย)
---------------------------------------------------------------------
local toggleHolder = create("Frame", {
    Name = "ToggleHolder",
    Size = UDim2.fromOffset(58, 58),
    Position = UDim2.fromOffset(16, 120),
    BackgroundTransparency = 1,
}, gui)

local toggleButton = create("TextButton", {
    Name = "ToggleButton",
    Size = UDim2.fromOffset(48, 48),
    Position = UDim2.fromOffset(5, 5),
    BackgroundColor3 = THEME.black,
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
    Text = "",
    AutoButtonColor = false,
}, toggleHolder)
corner(toggleButton, 15)
local toggleStroke = stroke(toggleButton, THEME.white, 1.8, 0.05)

create("ImageLabel", {
    Name = "ToggleIcon",
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(0.68, 0.68),
    Position = UDim2.fromScale(0.16, 0.16),
    Image = "rbxassetid://101603563351741",
    ImageColor3 = THEME.white,
    ScaleType = Enum.ScaleType.Fit,
}, toggleButton)

connect(toggleButton.MouseEnter, function()
    tween(toggleStroke, 0.15, {Color = THEME.accent})
end)
connect(toggleButton.MouseLeave, function()
    tween(toggleStroke, 0.15, {Color = THEME.white})
end)

---------------------------------------------------------------------
-- WINDOW
---------------------------------------------------------------------
local window = create("Frame", {
    Name = "MainWindow",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(650, 455),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
}, gui)
corner(window, 28)
local windowStroke = stroke(window, THEME.border, 1.2, 0.25)

-- CanvasGroup: ทุกอย่างในหน้าต่างจางหาย/โผล่พร้อมกัน (พื้นหลังอยู่ในนี้ด้วย)
local canvas = create("CanvasGroup", {
    Name = "WindowCanvas",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = THEME.panel,
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
    GroupTransparency = 0,
}, window)
corner(canvas, 28)

local windowScale = create("UIScale", {}, window)

local function fitWindow()
    local vp = gui.AbsoluteSize
    if vp.X <= 0 or vp.Y <= 0 then return end
    normalScale = math.clamp(math.min((vp.X - 32) / 650, (vp.Y - 32) / 455, 1), 0.45, 1) * userScale
    if visible then windowScale.Scale = normalScale end
    reclamp(window)
    reclamp(toggleHolder)
end
fitWindow()
connect(gui:GetPropertyChangedSignal("AbsoluteSize"), fitWindow)

-- BACKGROUND FX (ลูกแสงเคลื่อนช้า ๆ) -------------------------------
-- เบา: ใช้ Tween วนซ้ำแค่ 3 ก้อน ไม่มี Heartbeat/ลูปคำนวณเอง
-- หยุดทำงานอัตโนมัติตอนซ่อนเมนู และปิดได้จากแท็บ "อื่น ๆ"
local bgEnabled = true
local bgLayer = create("Frame", {
    Name = "BackgroundFX",
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 0,
}, canvas)

local ORBS = {
    {color = THEME.accent,                  size = 300, from = UDim2.fromScale(0.08, 0.15), to = UDim2.fromScale(0.40, 0.50), time = 11},
    {color = Color3.fromRGB(150, 105, 255), size = 260, from = UDim2.fromScale(0.70, 0.60), to = UDim2.fromScale(0.45, 0.10), time = 14},
    {color = Color3.fromRGB(70, 200, 220),  size = 220, from = UDim2.fromScale(0.85, 0.05), to = UDim2.fromScale(0.60, 0.65), time = 17},
}
local orbFrames, orbTweens = {}, {}

for i, o in ipairs(ORBS) do
    local orb = create("Frame", {
        Name = "Orb" .. i,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(o.size, o.size),
        Position = o.from,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, bgLayer)
    -- ซ้อนวงกลม 3 ชั้นให้ขอบดูฟุ้ง (ไม่ต้องใช้รูปภาพ)
    for _, layer in ipairs({{1, 0.95}, {0.68, 0.92}, {0.4, 0.88}}) do
        local c = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(layer[1], layer[1]),
            BackgroundColor3 = o.color,
            BackgroundTransparency = layer[2],
            BorderSizePixel = 0,
        }, orb)
        create("UICorner", {CornerRadius = UDim.new(0.5, 0)}, c)
    end
    orbFrames[i] = orb
end

local function stopBackground()
    for i, tw in pairs(orbTweens) do
        tw:Cancel()
        orbTweens[i] = nil
    end
end

local function startBackground()
    for i, orb in ipairs(orbFrames) do
        if not orbTweens[i] then
            local tw = TweenService:Create(orb, TweenInfo.new(
                ORBS[i].time, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
                {Position = ORBS[i].to})
            orbTweens[i] = tw
            tw:Play()
        end
    end
end

local function refreshBackground()
    bgLayer.Visible = bgEnabled
    if bgEnabled and visible then
        startBackground()
    else
        stopBackground()
    end
end

-- HEADER ------------------------------------------------------------
local header = create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 64),
    BackgroundColor3 = THEME.panelSoft,
    BackgroundTransparency = 0.1,
    BorderSizePixel = 0,
}, canvas)

create("Frame", { -- เส้นคั่นใต้ header
    Size = UDim2.new(1, 0, 0, 1),
    Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = THEME.border,
    BackgroundTransparency = 0.8,
    BorderSizePixel = 0,
}, header)

local logoDot = create("Frame", {
    Size = UDim2.fromOffset(10, 10),
    Position = UDim2.fromOffset(24, 27),
    BackgroundColor3 = Color3.fromRGB(90, 210, 140), -- ค่า เดิม THEME.accent
    BorderSizePixel = 0,
}, header)
corner(logoDot, 5)

local title = label(header, "VOID", 20, THEME.white, Enum.Font.GothamBold)
title.Position = UDim2.fromOffset(44, 11)
title.Size = UDim2.new(1, -120, 0, 24)
local subtitle = label(header, "Prison Life  •  Mobile Ready  •  v3.1.0", 11, THEME.muted)
subtitle.Position = UDim2.fromOffset(45, 36)
subtitle.Size = UDim2.new(1, -120, 0, 18)

local closeButton = create("TextButton", {
    Name = "CloseButton",
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -18, 0.5, 0),
    Size = UDim2.fromOffset(34, 34),
    BackgroundColor3 = THEME.card,
    BorderSizePixel = 0,
    Text = "×",
    TextColor3 = THEME.white,
    TextSize = 22,
    Font = Enum.Font.Gotham,
    AutoButtonColor = false,
}, header)
corner(closeButton, 12)
connect(closeButton.MouseEnter, function()
    tween(closeButton, 0.15, {BackgroundColor3 = Color3.fromRGB(170, 60, 70)})
end)
connect(closeButton.MouseLeave, function()
    tween(closeButton, 0.15, {BackgroundColor3 = THEME.card})
end)

-- SIDEBAR -----------------------------------------------------------
local sidebar = create("Frame", {
    Name = "Sidebar",
    Position = UDim2.fromOffset(0, 64),
    Size = UDim2.new(0, 164, 1, -64),
    BackgroundColor3 = THEME.panelSoft,
    BackgroundTransparency = 0.25,
    BorderSizePixel = 0,
}, canvas)

local tabList = create("ScrollingFrame", {
    Name = "TabList",
    Size = UDim2.new(1, 0, 1, -76),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 0,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
}, sidebar)
padding(tabList, 12, 14, 12, 0)
create("UIListLayout", {
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, tabList)

-- โปรไฟล์ผู้เล่นด้านล่าง sidebar
local profile = create("Frame", {
    Name = "Profile",
    AnchorPoint = Vector2.new(0, 1),
    Position = UDim2.new(0, 12, 1, -12),
    Size = UDim2.new(1, -24, 0, 52),
    BackgroundColor3 = THEME.card,
    BackgroundTransparency = 0.2,
    BorderSizePixel = 0,
}, sidebar)
corner(profile, 16)
stroke(profile, THEME.border, 1, 0.75)

local avatar = create("ImageLabel", {
    Size = UDim2.fromOffset(34, 34),
    Position = UDim2.fromOffset(9, 9),
    BackgroundColor3 = THEME.off,
    BorderSizePixel = 0,
    Image = "",
}, profile)
corner(avatar, 17)

local pName = label(profile, LocalPlayer and LocalPlayer.DisplayName or "Player", 12, THEME.white, Enum.Font.GothamMedium)
pName.Position = UDim2.fromOffset(51, 9)
pName.Size = UDim2.new(1, -58, 0, 18)
pName.TextTruncate = Enum.TextTruncate.AtEnd
local pSub = label(profile, "พร้อมใช้งาน", 10, THEME.accent)
pSub.Position = UDim2.fromOffset(51, 27)
pSub.Size = UDim2.new(1, -58, 0, 16)

task.spawn(function()
    pcall(function()
        local img = Players:GetUserThumbnailAsync(LocalPlayer.UserId,
            Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
        avatar.Image = img
    end)
end)

-- CONTENT -----------------------------------------------------------
local content = create("Frame", {
    Name = "Content",
    Position = UDim2.fromOffset(164, 64),
    Size = UDim2.new(1, -164, 1, -64),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
}, canvas)

local contentTitle = label(content, "", 18, THEME.white, Enum.Font.GothamBold)
contentTitle.Position = UDim2.fromOffset(26, 16)
contentTitle.Size = UDim2.new(1, -220, 0, 26)

local contentHint = label(content, "", 12, THEME.muted)
contentHint.Position = UDim2.fromOffset(27, 44)
contentHint.Size = UDim2.new(1, -220, 0, 20)
contentHint.TextTruncate = Enum.TextTruncate.AtEnd

local searchBox = create("TextBox", {
    Name = "Search",
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -22, 0, 18),
    Size = UDim2.fromOffset(150, 32),
    BackgroundColor3 = THEME.card,
    BackgroundTransparency = 0.15,
    BorderSizePixel = 0,
    PlaceholderText = "ค้นหา...",
    PlaceholderColor3 = THEME.muted,
    Text = "",
    TextColor3 = THEME.white,
    TextSize = 12,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false,
}, content)
corner(searchBox, 12)
padding(searchBox, 10, 0, 10, 0)
local searchStroke = stroke(searchBox, THEME.border, 1, 0.75)
connect(searchBox.Focused, function() tween(searchStroke, 0.15, {Color = THEME.accent, Transparency = 0.2}) end)
connect(searchBox.FocusLost, function() tween(searchStroke, 0.15, {Color = THEME.border, Transparency = 0.75}) end)

---------------------------------------------------------------------
-- TOAST (การแจ้งเตือน)
---------------------------------------------------------------------
local toastHolder = create("Frame", {
    Name = "Toasts",
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -24),
    Size = UDim2.fromOffset(300, 200),
    BackgroundTransparency = 1,
}, gui)
create("UIListLayout", {
    VerticalAlignment = Enum.VerticalAlignment.Bottom,
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, toastHolder)

local activeToasts = {}

local function removeToast(entry)
    if entry.dead then return end
    entry.dead = true
    for i, e in ipairs(activeToasts) do
        if e == entry then table.remove(activeToasts, i) break end
    end
    local toast = entry.toast
    if not toast.Parent then return end
    -- จางหายเร็ว ๆ แล้วหดความสูงให้ toast อื่นเลื่อนลงนุ่ม ๆ ไม่กระชาก
    tween(toast, 0.14, {BackgroundTransparency = 1}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    tween(entry.stroke, 0.14, {Transparency = 1})
    tween(entry.bar, 0.14, {BackgroundTransparency = 1})
    tween(entry.text, 0.14, {TextTransparency = 1})
    local shrink = tween(toast, 0.2, {Size = UDim2.fromOffset(280, 0)}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    shrink.Completed:Connect(function() toast:Destroy() end)
end

local function notify(text, duration)
    -- ถ้ามีข้อความเดิมอยู่แล้ว ให้รีเซ็ตเวลาแทนการซ้อนเพิ่ม (กดรัว ๆ ไม่สะสม)
    for _, e in ipairs(activeToasts) do
        if e.message == text then
            e.token = e.token + 1
            local token = e.token
            task.delay(duration or 1.6, function()
                if e.token == token then removeToast(e) end
            end)
            return
        end
    end
    -- จำกัดสูงสุด 3 อัน
    while #activeToasts >= 3 do
        removeToast(activeToasts[1])
    end

    -- ใช้ Frame ธรรมดา (เบากว่า CanvasGroup บนมือถือ)
    local toast = create("Frame", {
        Size = UDim2.fromOffset(280, 40),
        BackgroundColor3 = THEME.panel,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, toastHolder)
    corner(toast, 14)
    local s = stroke(toast, THEME.accent, 1, 1)
    local bar = create("Frame", {
        Size = UDim2.new(0, 3, 0, 18), Position = UDim2.new(0, 12, 0.5, -9),
        BackgroundColor3 = THEME.accent, BackgroundTransparency = 1, BorderSizePixel = 0,
    }, toast)
    corner(bar, 2)
    local t = label(toast, text, 12, THEME.white, Enum.Font.GothamMedium)
    t.Position = UDim2.fromOffset(26, 0)
    t.Size = UDim2.new(1, -36, 1, 0)
    t.TextTruncate = Enum.TextTruncate.AtEnd
    t.TextTransparency = 1

    local entry = {toast = toast, stroke = s, bar = bar, text = t, message = text, token = 0, dead = false}
    table.insert(activeToasts, entry)

    tween(toast, 0.18, {BackgroundTransparency = 0.05})
    tween(s, 0.18, {Transparency = 0.5})
    tween(bar, 0.18, {BackgroundTransparency = 0})
    tween(t, 0.18, {TextTransparency = 0})

    task.delay(duration or 1.6, function()
        if entry.token == 0 then removeToast(entry) end
    end)
end

---------------------------------------------------------------------
-- PAGE / COMPONENTS
---------------------------------------------------------------------
local Page = {}
Page.__index = Page

local pages, pageOrder = {}, {}
local currentPage

local ROW_H = 38
local OPT_H = 28
local BOX_COLOR = Color3.fromRGB(23, 24, 30)

local function ensureGroup(self)
    if not self.group then self:AddSection("") end
    return self.group
end

local function addDivider(row, g)
    if g.order > 1 or g.hasHeader then
        create("Frame", {
            Position = UDim2.fromOffset(14, 0),
            Size = UDim2.new(1, -28, 0, 1),
            BackgroundColor3 = THEME.border,
            BackgroundTransparency = 0.85,
            BorderSizePixel = 0,
        }, row)
    end
end

-- แถวแบบกะทัดรัดอยู่ในกล่อง (groupbox) ปัจจุบันของหน้า
local function newRow(self, height)
    local g = ensureGroup(self)
    g.order = g.order + 1
    local row = create("Frame", {
        Size = UDim2.new(1, 0, 0, height),
        BackgroundColor3 = THEME.accentSoft,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = g.order,
        ClipsDescendants = true,
    }, g.box)
    addDivider(row, g)
    return row
end

local function rowLabel(row, text, rightReserve)
    local t = label(row, text or "", 13, THEME.white, Enum.Font.Gotham)
    t.Position = UDim2.fromOffset(14, 0)
    t.Size = UDim2.new(1, -(14 + (rightReserve or 0)), 0, ROW_H)
    t.TextTruncate = Enum.TextTruncate.AtEnd
    return t
end

function Page:_register(row, searchText)
    table.insert(self.items, {card = row, group = self.group, text = string.lower(searchText or "")})
end

function Page:ApplyFilter(query)
    query = string.lower(query or "")
    local titleMatch = {}
    for _, g in ipairs(self.groups) do
        titleMatch[g] = query ~= "" and g.titleLower ~= "" and string.find(g.titleLower, query, 1, true) ~= nil
    end
    local shown, groupShown = 0, {}
    for _, item in ipairs(self.items) do
        local match = query == "" or string.find(item.text, query, 1, true) ~= nil
            or (item.group ~= nil and titleMatch[item.group] == true)
        item.card.Visible = match
        if match then
            shown = shown + 1
            if item.group then groupShown[item.group] = true end
        end
    end
    for _, g in ipairs(self.groups) do
        g.box.Visible = (query == "") or groupShown[g] == true
    end
    self.Empty.Visible = (shown == 0)
end

-- เริ่มกล่องใหม่ (หัวข้อ + แถวตัวเลือกด้านใน) — ตัวเลือกที่เพิ่มต่อจากนี้จะอยู่ในกล่องนี้
function Page:AddSection(text)
    text = text or ""
    self.order = self.order + 1
    local box = create("Frame", {
        Size = UDim2.new(1, -6, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = BOX_COLOR,
        BackgroundTransparency = 0.1,
        BorderSizePixel = 0,
        LayoutOrder = self.order,
    }, self.Scroll)
    corner(box, 12)
    stroke(box, THEME.border, 1, 0.8)
    create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, box)
    create("UIPadding", {PaddingBottom = UDim.new(0, 4)}, box)

    local g = {box = box, order = 0, hasHeader = text ~= "", titleLower = string.lower(text)}
    if g.hasHeader then
        local header = create("Frame", {
            Size = UDim2.new(1, 0, 0, 40),
            BackgroundTransparency = 1,
            LayoutOrder = 0,
        }, box)
        local t = label(header, text, 14, THEME.white, Enum.Font.GothamMedium)
        t.Position = UDim2.fromOffset(14, 2)
        t.Size = UDim2.new(1, -28, 1, -2)
        t.TextTruncate = Enum.TextTruncate.AtEnd
    end
    table.insert(self.groups, g)
    self.group = g
    return g
end

function Page:AddInfo(text)
    local g = ensureGroup(self)
    g.order = g.order + 1
    local row = create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = g.order,
    }, g.box)
    create("UIPadding", {PaddingBottom = UDim.new(0, 10)}, row)
    addDivider(row, g)
    local t = label(row, text, 12, THEME.muted)
    t.Position = UDim2.fromOffset(14, 10)
    t.Size = UDim2.new(1, -28, 0, 0)
    t.AutomaticSize = Enum.AutomaticSize.Y
    t.TextWrapped = true
    t.TextYAlignment = Enum.TextYAlignment.Top
    self:_register(row, text)
    return row
end

function Page:AddToggle(opts)
    local state = opts.Default == true
    local hasDesc = opts.Description ~= nil and opts.Description ~= ""
    local row = newRow(self, hasDesc and 50 or ROW_H)

    local t = rowLabel(row, opts.Text or "Toggle", 64)
    if hasDesc then
        t.Position = UDim2.fromOffset(14, 6)
        t.Size = UDim2.new(1, -78, 0, 20)
        local d = label(row, opts.Description, 11, THEME.muted)
        d.Position = UDim2.fromOffset(14, 26)
        d.Size = UDim2.new(1, -78, 0, 16)
        d.TextTruncate = Enum.TextTruncate.AtEnd
    end

    local switch = create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0, (hasDesc and 50 or ROW_H) / 2),
        Size = UDim2.fromOffset(36, 20),
        BackgroundColor3 = THEME.off,
        BorderSizePixel = 0,
    }, row)
    corner(switch, 10)
    local knob = create("Frame", {
        Size = UDim2.fromOffset(14, 14),
        Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = THEME.white,
        BorderSizePixel = 0,
    }, switch)
    corner(knob, 7)

    local obj = {}
    local function render(animate)
        local dur = animate and 0.18 or 0
        tween(switch, dur, {BackgroundColor3 = state and THEME.accent or THEME.off})
        tween(knob, dur, {Position = state and UDim2.fromOffset(19, 3) or UDim2.fromOffset(3, 3)})
    end
    function obj:Set(v, silent)
        state = v and true or false
        render(true)
        if not silent then fire(opts.Callback, state) end
    end
    function obj:Get() return state end

    local hit = create("TextButton", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 5,
    }, row)
    connect(hit.MouseButton1Click, function() obj:Set(not state) end)

    render(false)
    self:_register(row, (opts.Text or "") .. " " .. (opts.Description or ""))
    return obj
end

function Page:AddSlider(opts)
    local min, max = opts.Min or 0, opts.Max or 100
    local step = opts.Step or 1
    local suffix = opts.Suffix or ""
    local decimals = step < 1 and 2 or 0
    local value = math.clamp(opts.Default or min, min, max)

    local row = newRow(self, ROW_H)
    local t = label(row, opts.Text or "Slider", 13, THEME.white, Enum.Font.Gotham)
    t.Position = UDim2.fromOffset(14, 0)
    t.Size = UDim2.new(0.4, -14, 1, 0)
    t.TextTruncate = Enum.TextTruncate.AtEnd

    local valueBox = create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.fromOffset(50, 22),
        BackgroundColor3 = THEME.panelSoft,
        BorderSizePixel = 0,
    }, row)
    corner(valueBox, 6)
    stroke(valueBox, THEME.border, 1, 0.8)
    local valueLabel = label(valueBox, "", 11, THEME.white, Enum.Font.GothamMedium)
    valueLabel.Size = UDim2.fromScale(1, 1)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Center

    local track = create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0.4, 0, 0.5, 0),
        Size = UDim2.new(0.6, -76, 0, 4),
        BackgroundColor3 = THEME.off,
        BorderSizePixel = 0,
    }, row)
    corner(track, 2)
    local fill = create("Frame", {
        Size = UDim2.fromScale(0, 1), BackgroundColor3 = THEME.accent, BorderSizePixel = 0,
    }, track)
    corner(fill, 2)
    local knob = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.fromOffset(14, 14),
        BackgroundColor3 = THEME.white,
        BorderSizePixel = 0,
    }, track)
    corner(knob, 7)

    local obj = {}
    local function render(animate)
        local ratio = (max == min) and 0 or (value - min) / (max - min)
        local dur = animate and 0.08 or 0
        tween(fill, dur, {Size = UDim2.fromScale(ratio, 1)}, Enum.EasingStyle.Linear)
        tween(knob, dur, {Position = UDim2.fromScale(ratio, 0.5)}, Enum.EasingStyle.Linear)
        valueLabel.Text = string.format("%." .. decimals .. "f", value) .. suffix
    end
    function obj:Set(v, silent)
        v = math.clamp(v, min, max)
        value = min + math.floor((v - min) / step + 0.5) * step
        value = math.clamp(value, min, max)
        render(true)
        if not silent then fire(opts.Callback, value) end
    end
    function obj:Get() return value end

    local hit = create("TextButton", {
        Position = UDim2.new(0.4, -8, 0, 0),
        Size = UDim2.new(0.6, -66, 1, 0),
        BackgroundTransparency = 1, Text = "", ZIndex = 5,
    }, row)

    local dragging = false
    local function updateFromX(x)
        local ratio = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        obj:Set(min + (max - min) * ratio)
    end
    connect(hit.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            self.Scroll.ScrollingEnabled = false
            tween(knob, 0.1, {Size = UDim2.fromOffset(18, 18)})
            updateFromX(input.Position.X)
            local endConn
            endConn = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    self.Scroll.ScrollingEnabled = true
                    tween(knob, 0.1, {Size = UDim2.fromOffset(14, 14)})
                    endConn:Disconnect()
                end
            end)
        end
    end)
    connect(UserInputService.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromX(input.Position.X)
        end
    end)

    render(false)
    self:_register(row, opts.Text)
    return obj
end

function Page:AddButton(opts)
    local hasDesc = opts.Description ~= nil and opts.Description ~= ""
    local H = hasDesc and 50 or ROW_H
    local row = newRow(self, H)
    local t = rowLabel(row, opts.Text or "Button", 40)
    if hasDesc then
        t.Position = UDim2.fromOffset(14, 6)
        t.Size = UDim2.new(1, -54, 0, 20)
        local d = label(row, opts.Description, 11, THEME.muted)
        d.Position = UDim2.fromOffset(14, 26)
        d.Size = UDim2.new(1, -54, 0, 16)
        d.TextTruncate = Enum.TextTruncate.AtEnd
    end
    local arrow = label(row, "›", 20, THEME.muted, Enum.Font.GothamBold)
    arrow.AnchorPoint = Vector2.new(1, 0.5)
    arrow.Position = UDim2.new(1, -14, 0, H / 2 - 1)
    arrow.Size = UDim2.fromOffset(18, 24)
    arrow.TextXAlignment = Enum.TextXAlignment.Center

    local hit = create("TextButton", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 5,
    }, row)
    connect(hit.MouseButton1Down, function() tween(row, 0.08, {BackgroundTransparency = 0.6}) end)
    connect(hit.MouseButton1Up, function() tween(row, 0.18, {BackgroundTransparency = 1}) end)
    connect(hit.MouseLeave, function() tween(row, 0.18, {BackgroundTransparency = 1}) end)
    connect(hit.MouseButton1Click, function()
        fire(opts.Callback)
        if opts.Notify ~= false then notify((opts.Text or "Button") .. " ✓") end
    end)
    self:_register(row, (opts.Text or "") .. " " .. (opts.Description or ""))
    return row
end

function Page:AddDropdown(opts)
    local options = opts.Options or {}
    local multi = opts.Multi == true
    local selected
    local chosen = {}
    if multi then
        local d = opts.Default
        if type(d) == "table" then
            for _, n in ipairs(d) do chosen[n] = true end
        elseif d ~= nil then
            chosen[d] = true
        end
    else
        selected = opts.Default or options[1]
    end
    local open = false
    local HEAD = ROW_H

    local row = newRow(self, HEAD)
    rowLabel(row, opts.Text or "Dropdown", 142)

    local pill = create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0, HEAD / 2),
        Size = UDim2.fromOffset(122, 24),
        BackgroundColor3 = THEME.panelSoft,
        BorderSizePixel = 0,
    }, row)
    corner(pill, 6)
    stroke(pill, THEME.border, 1, 0.8)
    local valueLabel = label(pill, "", 11, THEME.white, Enum.Font.GothamMedium)
    valueLabel.Position = UDim2.fromOffset(8, 0)
    valueLabel.Size = UDim2.new(1, -24, 1, 0)
    valueLabel.TextTruncate = Enum.TextTruncate.AtEnd
    local chevron = label(pill, "›", 16, THEME.muted, Enum.Font.GothamBold)
    chevron.Rotation = 90
    chevron.AnchorPoint = Vector2.new(1, 0.5)
    chevron.Position = UDim2.new(1, -6, 0.5, 0)
    chevron.Size = UDim2.fromOffset(12, 18)
    chevron.TextXAlignment = Enum.TextXAlignment.Center

    local optionButtons, indicators = {}, {}
    local obj = {}

    local function isSelected(name)
        if multi then return chosen[name] == true end
        return name == selected
    end
    local function getList()
        local list = {}
        for _, n in ipairs(options) do
            if chosen[n] then table.insert(list, n) end
        end
        return list
    end
    local function summary()
        if not multi then return tostring(selected or "") end
        local list = getList()
        if #list == 0 then return "ไม่ได้เลือก" end
        if #list == 1 then return tostring(list[1]) end
        return "เลือก " .. #list .. " รายการ"
    end
    local function refreshOptions()
        valueLabel.Text = summary()
        for name, b in pairs(optionButtons) do
            local sel = isSelected(name)
            local props = {BackgroundColor3 = sel and THEME.accentSoft or THEME.panelSoft}
            if open then props.BackgroundTransparency = sel and 0 or 0.35 end
            tween(b, 0.15, props)
            if indicators[name] then
                tween(indicators[name], 0.15, {BackgroundColor3 = sel and THEME.accent or THEME.off})
            end
        end
    end
    function obj:Set(v, silent)
        if multi then
            chosen = {}
            if type(v) == "table" then
                for _, n in ipairs(v) do chosen[n] = true end
            end
        else
            selected = v
        end
        refreshOptions()
        if not silent then fire(opts.Callback, multi and getList() or selected) end
    end
    function obj:Get()
        if multi then return getList() end
        return selected
    end

    -- ปรับความสูงทันที (ไม่ tween) กันการ์ดข้างล่างตามไม่ทันแล้วซ้อนทับ
    local openToken = 0
    local function expandedHeight() return HEAD + #options * OPT_H + 6 end
    local function setOpen(state)
        open = state
        openToken = openToken + 1
        local token = openToken
        tween(chevron, 0.2, {Rotation = state and -90 or 90})
        if state then
            row.Size = UDim2.new(1, 0, 0, expandedHeight())
            for name, b in pairs(optionButtons) do
                b.Visible = true
                b.BackgroundTransparency = 1
                b.TextTransparency = 1
                tween(b, 0.18, {
                    BackgroundTransparency = isSelected(name) and 0 or 0.35,
                    TextTransparency = 0,
                })
                if indicators[name] then
                    indicators[name].BackgroundTransparency = 1
                    tween(indicators[name], 0.18, {BackgroundTransparency = 0})
                end
            end
        else
            for name, b in pairs(optionButtons) do
                tween(b, 0.1, {BackgroundTransparency = 1, TextTransparency = 1})
                if indicators[name] then
                    tween(indicators[name], 0.1, {BackgroundTransparency = 1})
                end
            end
            task.delay(0.1, function()
                if token == openToken and not open then
                    row.Size = UDim2.new(1, 0, 0, HEAD)
                    for _, b in pairs(optionButtons) do b.Visible = false end
                end
            end)
        end
    end

    local function buildOptions()
        for _, bb in pairs(optionButtons) do bb:Destroy() end
        optionButtons, indicators = {}, {}
        for i, name in ipairs(options) do
            local b = create("TextButton", {
                Position = UDim2.new(0, 10, 0, HEAD + (i - 1) * OPT_H),
                Size = UDim2.new(1, -20, 0, OPT_H - 3),
                BackgroundColor3 = THEME.panelSoft,
                BackgroundTransparency = 0.35,
                BorderSizePixel = 0,
                Text = tostring(name),
                TextColor3 = THEME.white,
                TextSize = 12,
                Font = Enum.Font.Gotham,
                AutoButtonColor = false,
                Visible = open,
            }, row)
            corner(b, 7)
            optionButtons[name] = b
            if multi then
                b.TextXAlignment = Enum.TextXAlignment.Left
                padding(b, 12, 0, 36, 0)
                local box = create("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -10, 0.5, 0),
                    Size = UDim2.fromOffset(14, 14),
                    BackgroundColor3 = THEME.off,
                    BorderSizePixel = 0,
                }, b)
                corner(box, 4)
                indicators[name] = box
            end
            connect(b.MouseButton1Click, function()
                if multi then
                    chosen[name] = not chosen[name] or nil
                    refreshOptions()
                    fire(opts.Callback, getList())
                else
                    obj:Set(name)
                    setOpen(false)
                end
            end)
        end
        if open then row.Size = UDim2.new(1, 0, 0, expandedHeight()) end
    end
    buildOptions()

    function obj:SetOptions(list, keep)
        options = list or {}
        if multi then
            local kept = {}
            if keep then
                for _, n in ipairs(options) do
                    if chosen[n] then kept[n] = true end
                end
            end
            chosen = kept
        else
            local found = false
            for _, n in ipairs(options) do
                if n == selected then found = true end
            end
            if not found then selected = options[1] end
        end
        buildOptions()
        refreshOptions()
    end

    local hit = create("TextButton", {
        Size = UDim2.new(1, 0, 0, HEAD), BackgroundTransparency = 1, Text = "", ZIndex = 5,
    }, row)
    connect(hit.MouseButton1Click, function() setOpen(not open) end)

    refreshOptions()
    self:_register(row, (opts.Text or "") .. " " .. table.concat(options, " "))
    return obj
end

function Page:AddColorPicker(opts)
    local HEAD, EXPANDED = ROW_H, ROW_H + 124
    local open = false
    local h, sat, val = (opts.Default or THEME.accent):ToHSV()
    local current = Color3.fromHSV(h, sat, val)

    local row = newRow(self, HEAD)
    rowLabel(row, opts.Text or "Color", 120)

    local swatch = create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0, HEAD / 2),
        Size = UDim2.fromOffset(32, 20),
        BackgroundColor3 = current,
        BorderSizePixel = 0,
    }, row)
    corner(swatch, 6)
    stroke(swatch, THEME.white, 1, 0.7)

    local hexLabel = label(row, "", 11, THEME.muted, Enum.Font.GothamMedium)
    hexLabel.AnchorPoint = Vector2.new(1, 0.5)
    hexLabel.Position = UDim2.new(1, -54, 0, HEAD / 2)
    hexLabel.Size = UDim2.fromOffset(64, 20)
    hexLabel.TextXAlignment = Enum.TextXAlignment.Right

    local panel = create("Frame", {
        Position = UDim2.fromOffset(0, HEAD),
        Size = UDim2.new(1, 0, 0, EXPANDED - HEAD),
        BackgroundTransparency = 1,
        Visible = false,
    }, row)

    local presets = {
        Color3.fromRGB(105, 155, 255), Color3.fromRGB(150, 105, 255), Color3.fromRGB(70, 200, 220),
        Color3.fromRGB(90, 210, 140),  Color3.fromRGB(240, 220, 90),  Color3.fromRGB(255, 160, 80),
        Color3.fromRGB(255, 90, 100),  Color3.fromRGB(255, 120, 170), Color3.fromRGB(245, 247, 255),
        Color3.fromRGB(120, 124, 138),
    }
    local presetRow = create("Frame", {
        Position = UDim2.fromOffset(14, 4),
        Size = UDim2.new(1, -28, 0, 22),
        BackgroundTransparency = 1,
    }, panel)
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, presetRow)

    local sliders = {}
    local function makeBar(y, onChange)
        local track = create("Frame", {
            Position = UDim2.new(0, 14, 0, y),
            Size = UDim2.new(1, -28, 0, 8),
            BackgroundColor3 = THEME.white,
            BorderSizePixel = 0,
        }, panel)
        corner(track, 4)
        local grad = create("UIGradient", {}, track)
        local knob = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0, 0.5),
            Size = UDim2.fromOffset(14, 14),
            BackgroundColor3 = THEME.white,
            BorderSizePixel = 0,
        }, track)
        corner(knob, 7)
        stroke(knob, THEME.black, 1.5, 0.35)

        local hitBar = create("TextButton", {
            Position = UDim2.new(0, 8, 0, y - 9),
            Size = UDim2.new(1, -16, 0, 26),
            BackgroundTransparency = 1, Text = "", ZIndex = 5,
        }, panel)
        local dragging = false
        local function updateFromX(x)
            local ratio = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
            onChange(ratio)
        end
        connect(hitBar.InputBegan, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                self.Scroll.ScrollingEnabled = false
                updateFromX(input.Position.X)
                local endConn
                endConn = input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                        self.Scroll.ScrollingEnabled = true
                        endConn:Disconnect()
                    end
                end)
            end
        end)
        connect(UserInputService.InputChanged, function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch) then
                updateFromX(input.Position.X)
            end
        end)
        return {grad = grad, knob = knob}
    end

    local function render()
        current = Color3.fromHSV(h, sat, val)
        swatch.BackgroundColor3 = current
        hexLabel.Text = string.format("#%02X%02X%02X",
            math.floor(current.R * 255 + 0.5), math.floor(current.G * 255 + 0.5), math.floor(current.B * 255 + 0.5))
        sliders.hue.knob.Position = UDim2.fromScale(h, 0.5)
        sliders.sat.knob.Position = UDim2.fromScale(sat, 0.5)
        sliders.val.knob.Position = UDim2.fromScale(val, 0.5)
        sliders.sat.grad.Color = ColorSequence.new(Color3.fromHSV(h, 0, val), Color3.fromHSV(h, 1, val))
        sliders.val.grad.Color = ColorSequence.new(Color3.fromHSV(h, sat, 0), Color3.fromHSV(h, sat, 1))
    end
    local function commit()
        render()
        fire(opts.Callback, current)
    end

    sliders.hue = makeBar(44, function(r) h = math.min(r, 0.999); commit() end)
    sliders.sat = makeBar(70, function(r) sat = r; commit() end)
    sliders.val = makeBar(96, function(r) val = r; commit() end)
    sliders.hue.grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0,     Color3.fromHSV(0, 1, 1)),
        ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
        ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)),
        ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
        ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)),
        ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
        ColorSequenceKeypoint.new(1,     Color3.fromHSV(0, 1, 1)),
    })

    for i, c in ipairs(presets) do
        local b = create("TextButton", {
            Size = UDim2.fromOffset(22, 22),
            BackgroundColor3 = c,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = i,
        }, presetRow)
        corner(b, 6)
        stroke(b, THEME.white, 1, 0.75)
        connect(b.MouseButton1Click, function()
            h, sat, val = c:ToHSV()
            commit()
        end)
    end

    local obj = {}
    function obj:Set(color, silent)
        h, sat, val = color:ToHSV()
        if silent then render() else commit() end
    end
    function obj:Get() return current end

    local hit = create("TextButton", {
        Size = UDim2.new(1, 0, 0, HEAD), BackgroundTransparency = 1, Text = "", ZIndex = 5,
    }, row)
    connect(hit.MouseButton1Click, function()
        open = not open
        panel.Visible = open
        row.Size = UDim2.new(1, 0, 0, open and EXPANDED or HEAD)
    end)

    render()
    self:_register(row, opts.Text)
    return obj
end

function Page:AddInput(opts)
    local row = newRow(self, ROW_H)
    rowLabel(row, opts.Text or "Input", 154)

    local box = create("TextBox", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.fromOffset(134, 24),
        BackgroundColor3 = THEME.panelSoft,
        BorderSizePixel = 0,
        Text = tostring(opts.Default or ""),
        PlaceholderText = opts.Placeholder or "Input",
        PlaceholderColor3 = THEME.muted,
        TextColor3 = THEME.white,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)
    corner(box, 6)
    padding(box, 8, 0, 8, 0)
    local st = stroke(box, THEME.border, 1, 0.8)
    connect(box.Focused, function() tween(st, 0.15, {Color = THEME.accent, Transparency = 0.2}) end)

    local numeric = opts.Numeric == true
    local last = box.Text
    if numeric then
        connect(box:GetPropertyChangedSignal("Text"), function()
            local cleaned = (string.gsub(box.Text, "[^%d%.%-]", ""))
            if cleaned ~= box.Text then box.Text = cleaned end
        end)
    end

    local obj = {}
    local function commit(silent)
        local value = box.Text
        if numeric then
            local n = tonumber(value)
            if n == nil then
                box.Text = last
                return
            end
            if opts.Min then n = math.max(n, opts.Min) end
            if opts.Max then n = math.min(n, opts.Max) end
            box.Text = tostring(n)
            value = n
        end
        last = box.Text
        if not silent then fire(opts.Callback, value) end
    end
    connect(box.FocusLost, function()
        tween(st, 0.15, {Color = THEME.border, Transparency = 0.8})
        commit(false)
    end)
    function obj:Set(v, silent) box.Text = tostring(v); commit(silent) end
    function obj:Get() return numeric and tonumber(box.Text) or box.Text end

    self:_register(row, opts.Text)
    return obj
end

function Page:AddKeybind(opts)
    local key = opts.Default
    local listening = false
    local row = newRow(self, ROW_H)
    rowLabel(row, opts.Text or "Keybind", 90)

    local pill = create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.fromOffset(70, 24),
        BackgroundColor3 = THEME.panelSoft,
        BorderSizePixel = 0,
    }, row)
    corner(pill, 6)
    local pst = stroke(pill, THEME.border, 1, 0.8)
    local pl = label(pill, "", 11, THEME.white, Enum.Font.GothamMedium)
    pl.Size = UDim2.fromScale(1, 1)
    pl.TextXAlignment = Enum.TextXAlignment.Center

    local function render()
        if listening then
            pl.Text = "กดปุ่ม..."
            pl.TextColor3 = THEME.accent
            tween(pst, 0.15, {Color = THEME.accent, Transparency = 0.2})
        else
            pl.Text = key and key.Name or "..."
            pl.TextColor3 = THEME.white
            tween(pst, 0.15, {Color = THEME.border, Transparency = 0.8})
        end
    end

    local obj = {}
    function obj:Set(k, silent)
        key = k
        render()
        if not silent then fire(opts.Callback, key) end
    end
    function obj:Get() return key end

    local hit = create("TextButton", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 5,
    }, row)
    connect(hit.MouseButton1Click, function()
        listening = true
        keybindListening = true
        render()
    end)

    connect(UserInputService.InputBegan, function(input, processed)
        if listening then
            if input.UserInputType == Enum.UserInputType.Keyboard then
                listening = false
                task.defer(function() keybindListening = false end)
                if input.KeyCode == Enum.KeyCode.Backspace then
                    obj:Set(nil)
                elseif input.KeyCode ~= Enum.KeyCode.Escape then
                    obj:Set(input.KeyCode)
                else
                    render()
                end
            end
            return
        end
        if not processed and key and input.KeyCode == key then
            fire(opts.OnPress)
        end
    end)

    render()
    self:_register(row, opts.Text)
    return obj
end

function Page:AddSegmented(opts)
    local options = opts.Options or {}
    local selected = opts.Default or options[1]
    local row = newRow(self, 64)
    local t = label(row, opts.Text or "Segmented", 13, THEME.white, Enum.Font.Gotham)
    t.Position = UDim2.fromOffset(14, 6)
    t.Size = UDim2.new(1, -28, 0, 20)
    t.TextTruncate = Enum.TextTruncate.AtEnd

    local bar = create("Frame", {
        Position = UDim2.fromOffset(14, 30),
        Size = UDim2.new(1, -28, 0, 26),
        BackgroundColor3 = THEME.panelSoft,
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
    }, row)
    corner(bar, 8)

    local buttons = {}
    local n = math.max(#options, 1)
    local function refresh()
        for name, b in pairs(buttons) do
            local sel = name == selected
            tween(b, 0.15, {
                BackgroundTransparency = sel and 0 or 1,
                TextColor3 = sel and THEME.white or THEME.muted,
            })
        end
    end

    local obj = {}
    function obj:Set(v, silent)
        selected = v
        refresh()
        if not silent then fire(opts.Callback, selected) end
    end
    function obj:Get() return selected end

    for i, name in ipairs(options) do
        local b = create("TextButton", {
            Position = UDim2.new((i - 1) / n, 2, 0, 2),
            Size = UDim2.new(1 / n, -4, 1, -4),
            BackgroundColor3 = THEME.accentSoft,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Text = tostring(name),
            TextColor3 = THEME.muted,
            TextSize = 12,
            Font = Enum.Font.GothamMedium,
            AutoButtonColor = false,
        }, bar)
        corner(b, 6)
        buttons[name] = b
        connect(b.MouseButton1Click, function() obj:Set(name) end)
    end

    refresh()
    self:_register(row, (opts.Text or "") .. " " .. table.concat(options, " "))
    return obj
end

function Page:AddProgress(opts)
    local value = math.clamp(opts.Value or 0, 0, 1)
    local row = newRow(self, 46)
    local t = label(row, opts.Text or "Progress", 13, THEME.white, Enum.Font.Gotham)
    t.Position = UDim2.fromOffset(14, 6)
    t.Size = UDim2.new(1, -90, 0, 20)
    t.TextTruncate = Enum.TextTruncate.AtEnd

    local pct = label(row, "", 11, THEME.accent, Enum.Font.GothamBold)
    pct.AnchorPoint = Vector2.new(1, 0)
    pct.Position = UDim2.new(1, -14, 0, 7)
    pct.Size = UDim2.fromOffset(60, 18)
    pct.TextXAlignment = Enum.TextXAlignment.Right

    local track = create("Frame", {
        Position = UDim2.new(0, 14, 0, 32),
        Size = UDim2.new(1, -28, 0, 6),
        BackgroundColor3 = THEME.off,
        BorderSizePixel = 0,
    }, row)
    corner(track, 3)
    local fill = create("Frame", {
        Size = UDim2.fromScale(value, 1), BackgroundColor3 = THEME.accent, BorderSizePixel = 0,
    }, track)
    corner(fill, 3)

    local obj = {}
    local function render(animate)
        tween(fill, animate and 0.25 or 0, {Size = UDim2.fromScale(value, 1)})
        pct.Text = math.floor(value * 100 + 0.5) .. "%"
    end
    function obj:Set(v) value = math.clamp(v, 0, 1); render(true) end
    function obj:Get() return value end

    render(false)
    self:_register(row, opts.Text)
    return obj
end

local function createPage(name, hint)
    local holder = create("CanvasGroup", {
        Name = "Page_" .. name,
        Position = UDim2.new(0, 0, 0, 80),
        Size = UDim2.new(1, 0, 1, -80),
        BackgroundTransparency = 1,
        GroupTransparency = 1,
        Visible = false,
    }, content)

    local scroll = create("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = THEME.accent,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
    }, holder)
    padding(scroll, 22, 4, 16, 14)
    create("UIListLayout", {
        Padding = UDim.new(0, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, scroll)

    local empty = label(scroll, "ไม่พบผลลัพธ์", 13, THEME.muted)
    empty.Size = UDim2.new(1, -6, 0, 40)
    empty.TextXAlignment = Enum.TextXAlignment.Center
    empty.LayoutOrder = 99999
    empty.Visible = false

    local page = setmetatable({
        Name = name, Hint = hint, Holder = holder, Scroll = scroll,
        Empty = empty, items = {}, order = 0, groups = {}, group = nil,
    }, Page)
    pages[name] = page
    table.insert(pageOrder, name)
    return page
end

---------------------------------------------------------------------
-- TABS
---------------------------------------------------------------------
local tabButtons = {}

local function showTab(name)
    local page = pages[name]
    if not page or page == currentPage then return end
    local old = currentPage
    currentPage = page

    -- sidebar state
    for tabName, t in pairs(tabButtons) do
        local sel = tabName == name
        tween(t.button, 0.2, {BackgroundTransparency = sel and 0.15 or 1})
        tween(t.name, 0.2, {TextColor3 = sel and THEME.white or THEME.muted})
        tween(t.icon, 0.2, {TextColor3 = sel and THEME.accent or THEME.muted})
        tween(t.bar, 0.25, {Size = UDim2.fromOffset(3, sel and 18 or 0)})
    end

    -- heading
    contentTitle.Text = name
    contentHint.Text = page.Hint or ""
    contentTitle.TextTransparency, contentHint.TextTransparency = 1, 1
    tween(contentTitle, 0.3, {TextTransparency = 0})
    tween(contentHint, 0.3, {TextTransparency = 0})

    -- old page out
    if old then
        old.Holder.Visible = false
        old.Holder.GroupTransparency = 1
    end

    -- new page in
    searchBox.Text = ""
    page:ApplyFilter("")
    page.Holder.Position = UDim2.new(0, 14, 0, 80)
    page.Holder.GroupTransparency = 1
    page.Holder.Visible = true
    tween(page.Holder, 0.32, {GroupTransparency = 0, Position = UDim2.new(0, 0, 0, 80)})
end

connect(searchBox:GetPropertyChangedSignal("Text"), function()
    if currentPage then currentPage:ApplyFilter(searchBox.Text) end
end)

local function createTab(name, icon, hint)
    local index = #pageOrder + 1
    local page = createPage(name, hint)

    local button = create("TextButton", {
        Name = "Tab_" .. index,
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = THEME.accentSoft,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = index,
    }, tabList)
    corner(button, 14)

    local bar = create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 3, 0.5, 0),
        Size = UDim2.fromOffset(3, 0),
        BackgroundColor3 = THEME.accent,
        BorderSizePixel = 0,
    }, button)
    corner(bar, 2)

    local iconLabel = label(button, icon, 15, THEME.muted, Enum.Font.GothamBold)
    iconLabel.Position = UDim2.fromOffset(14, 0)
    iconLabel.Size = UDim2.new(0, 22, 1, 0)
    iconLabel.TextXAlignment = Enum.TextXAlignment.Center

    local nameLabel = label(button, name, 13, THEME.muted, Enum.Font.GothamMedium)
    nameLabel.Position = UDim2.fromOffset(44, 0)
    nameLabel.Size = UDim2.new(1, -52, 1, 0)

    tabButtons[name] = {button = button, bar = bar, icon = iconLabel, name = nameLabel}

    connect(button.MouseEnter, function()
        if currentPage ~= page then tween(button, 0.15, {BackgroundTransparency = 0.6}) end
    end)
    connect(button.MouseLeave, function()
        if currentPage ~= page then tween(button, 0.15, {BackgroundTransparency = 1}) end
    end)
    connect(button.MouseButton1Click, function() showTab(name) end)
    return page
end

---------------------------------------------------------------------
-- VOID CONTENT: PRISON LIFE
-- UI สำหรับ Prison Life: เชื่อมระบบจริงจากไฟล์หลักผ่าน Handlers[id]
-- ปุ่มใช้ id ขึ้นต้นด้วย "btn_" เช่น Handlers.btn_TeleportOutside
-- ควบคุมค่าจากโค้ดได้ผ่าน Controls[id]:Set(v) / :Get()
local Handlers = {}
local Controls = {}

local function cb(id)
    return function(...)
        local f = Handlers[id]
        if f then return f(...) end
    end
end

local function Check(page, id, text, default, desc)
    local c = page:AddToggle({Text = text, Description = desc, Default = default == true, Callback = cb(id)})
    Controls[id] = c
    return c
end

local function Slider(page, id, text, default, min, max, rounding)
    local step = 1 / (10 ^ (rounding or 0))
    local c = page:AddSlider({Text = text, Min = min, Max = max, Default = default, Step = step, Callback = cb(id)})
    Controls[id] = c
    return c
end

local function Drop(page, id, text, values, defaultIndex)
    local c = page:AddDropdown({Text = text, Options = values, Default = values[defaultIndex or 1], Callback = cb(id)})
    Controls[id] = c
    return c
end

local function Btn(page, text, id)
    return page:AddButton({Text = text, Callback = cb("btn_" .. id)})
end

local function Color(page, id, title, color)
    local c = page:AddColorPicker({Text = title, Default = color, Callback = cb(id)})
    Controls[id] = c
    return c
end

local info     = createTab("ข้อมูล", "i", "ข้อมูลสคริปต์และสถานะระบบ")
local combat   = createTab("ต่อสู้", "×", "Silent Aim และ Aimbot")
local weapons  = createTab("อาวุธ", "⚔", "กระสุนและความเร็วการยิง")
local esp      = createTab("ESP", "◉", "แสดงข้อมูลผู้เล่น")
local farm     = createTab("ฟาร์ม", "□", "เก็บอาวุธอัตโนมัติ")
local movement = createTab("เคลื่อนที่", "↗", "Noclip วาร์ป และรถ")
local settings = createTab("ตั้งค่า", "⚙", "การตั้งค่าเมนูและภาพ")

-- ข้อมูล
info:AddSection("VOID • PRISON LIFE")
info:AddInfo("เวอร์ชัน : 3.1.0\nเกม : Prison Life\nอินเทอร์เฟซ : VOIDGUI")
info:AddInfo("หน้านี้เป็นส่วนติดต่อผู้ใช้")
Btn(info, "ตรวจสอบสถานะระบบ", "CheckStatus")
info:AddSection("สถานะ")
info:AddInfo("Silent Aim / Aimbot / ESP / Auto Farm / Weapon Mods / Movement")
Btn(info, "รีเฟรชสถานะ", "RefreshStatus")

-- ต่อสู้
combat:AddSection("Silent Aim")
Check(combat, "SilentAimEnabled", "เปิด Silent Aim", true, "เล็งไปยังเป้าหมายโดยไม่หมุนกล้อง")
Check(combat, "AutoShootEnabled", "ยิงอัตโนมัติ", true)
Check(combat, "TeamCheck", "ตรวจสอบทีม", true, "ไม่เลือกผู้เล่นทีมเดียวกัน")
Check(combat, "WallCheck", "ตรวจสอบกำแพง", true, "เลือกเฉพาะเป้าหมายที่มองเห็น")
Check(combat, "ShieldBreaker", "ตรวจจับโล่ป้องกัน", true)
Slider(combat, "HitChance", "โอกาสโดนเป้าหมาย", 100, 0, 100, 0)
combat:AddSection("เป้าหมาย")
Slider(combat, "FOVRadius", "รัศมี FOV", 150, 30, 500, 0)
Check(combat, "ShowFOV", "แสดงวง FOV", true)
Drop(combat, "TargetPart", "ตำแหน่งเป้าหมาย", {"Head", "Torso", "Left Arm", "Right Arm"}, 1)
Check(combat, "RandomParts", "สุ่มตำแหน่งเป้าหมาย", false)
Check(combat, "CriminalsNoInmates", "อาชญากรไม่เลือกนักโทษ", true)
Check(combat, "InmatesNoCriminals", "นักโทษไม่เลือกอาชญากร", true)
combat:AddSection("Aimbot")
Check(combat, "AimbotEnabled", "เปิด Aimbot", false)
Slider(combat, "AimbotFOV", "ระยะตรวจจับ", 100, 50, 300, 0)
Slider(combat, "AimbotSmoothness", "ความนุ่มนวล", 0.5, 0.1, 1, 2)
Drop(combat, "AimbotTargetPart", "ส่วนของเป้าหมาย", {"Head", "Torso", "HumanoidRootPart"}, 1)
Check(combat, "AimbotTeamCheck", "ไม่เลือกคนทีมเดียวกัน", true)
Check(combat, "AimbotVisibleCheck", "ตรวจสอบการมองเห็น", true)
Btn(combat, "ตรวจสอบสถานะระบบเล็ง", "AimbotStatus")

-- อาวุธ
weapons:AddSection("การยิง")
Slider(weapons, "FireRateMultiplier", "อัตราการยิง", 1, 1, 10, 1)
Check(weapons, "InfiniteAmmo", "กระสุนไม่จำกัด", false)
Check(weapons, "AutoReload", "บรรจุกระสุนอัตโนมัติ", false)
Slider(weapons, "ReloadThreshold", "เกณฑ์เริ่มบรรจุ", 5, 0, 10, 0)
weapons:AddSection("คำสั่ง")
Btn(weapons, "รีโหลดอาวุธ", "ReloadWeapon")
Btn(weapons, "ตรวจสอบอาวุธปัจจุบัน", "CheckWeapon")

-- ESP
esp:AddSection("การแสดงผลผู้เล่น")
Check(esp, "ESPEnabled", "เปิด ESP", true)
Check(esp, "ESPShowBox", "แสดงกรอบ", true)
Check(esp, "ESPShowName", "แสดงชื่อ", true)
Check(esp, "ESPShowHealth", "แสดงพลังชีวิต", true)
Check(esp, "ESPShowDistance", "แสดงระยะห่าง", true)
Slider(esp, "ESPMaxDistance", "ระยะสูงสุด", 500, 100, 1000, 0)
Slider(esp, "ESPTextSize", "ขนาดตัวอักษร", 13, 10, 18, 0)
Slider(esp, "ESPBoxThickness", "ความหนากรอบ", 2, 1, 5, 0)

-- ฟาร์ม
farm:AddSection("เก็บอาวุธอัตโนมัติ")
Check(farm, "AutoFarmEnabled", "เปิด Auto Farm", false)
Check(farm, "DiscreteMode", "โหมดช้า", false, "ทำงานช้าลงและลดการเคลื่อนที่รวดเร็ว")
Check(farm, "ReturnToOriginal", "กลับจุดเริ่มต้น", true)
Slider(farm, "FarmDelay", "ช่วงเวลาระหว่างรายการ", 0.15, 0.1, 0.5, 2)
Btn(farm, "ค้นหาอาวุธ", "DetectWeapons")
Btn(farm, "เริ่มเก็บอาวุธ", "StartFarm")
Btn(farm, "เลือกอาวุธทั้งหมด", "SelectAllWeapons")
Btn(farm, "ยกเลิกอาวุธทั้งหมด", "DeselectAllWeapons")
farm:AddSection("รายการอาวุธ")
farm:AddInfo("รายการอาวุธจะถูกเติมจากไฟล์หลักหลังตรวจพบไอเทม")

-- เคลื่อนที่
movement:AddSection("การเคลื่อนที่")
Check(movement, "Noclip", "เดินทะลุ", false)
Check(movement, "InvisibleMode", "โหมดล่องหน", false)
Check(movement, "UnlimitedZoom", "ซูมกล้องไม่จำกัด", true)
Btn(movement, "รับไอเทมวาร์ป", "GetTeleportTool")
Btn(movement, "วาร์ปออกนอกคุก", "TeleportOutside")
Btn(movement, "วาร์ปไปข้างหน้า 3 studs", "TeleportForward")
movement:AddSection("รถ")
Check(movement, "VehicleSpeedEnabled", "เพิ่มความเร็วรถ", false)
Slider(movement, "VehicleSpeed", "ความเร็วสูงสุด", 150, 20, 500, 0)
movement:AddSection("สภาพตัวละคร")
Check(movement, "AutoTeleportOutside", "วาร์ปออกนอกคุกอัตโนมัติ", false)

-- ตั้งค่า
settings:AddSection("ภาพและบรรยากาศ")
Check(settings, "NoFog", "ปิดหมอก", false)
Check(settings, "AlwaysMorning", "เวลาเช้าตลอด", false)
Check(settings, "FullBright", "สว่างตลอด", false)
settings:AddSection("หน้าตาเมนู")
settings:AddToggle({Text = "แอนิเมชันเปิด/ปิดเมนู", Description = "เปิดไว้เพื่อความลื่นไหล", Default = true, Callback = function(v) animationsEnabled = v end})
settings:AddToggle({Text = "แสดงปุ่มลอย", Description = "ปิดแล้วใช้ปุ่มลัดแทน", Default = true, Callback = function(v) toggleHolder.Visible = v end})
settings:AddToggle({Text = "พื้นหลังเคลื่อนไหว", Description = "ปิดเพื่อประหยัดเครื่อง", Default = true, Callback = function(v) bgEnabled = v; refreshBackground() end})
settings:AddSlider({Text = "ความโปร่งใสหน้าต่าง", Min = 0, Max = 0.6, Default = 0.08, Step = 0.02, Callback = function(v) tween(canvas, 0.1, {BackgroundTransparency = v}) end})
settings:AddSlider({Text = "ขนาดหน้าต่าง", Min = 0.7, Max = 1.2, Default = 1, Step = 0.05, Suffix = "x", Callback = function(v) userScale = v; fitWindow() end})
settings:AddKeybind({Text = "ปุ่มลัดเปิด/ปิดเมนู", Default = Enum.KeyCode.RightShift, Callback = function(k) menuKey = k end})
settings:AddSection("ประสิทธิภาพ")

settings:AddSection("การทำงาน")
Btn(settings, "ปิดสคริปต์", "Unload")

-- SHOW / HIDE
---------------------------------------------------------------------
local function finishHide()
    window.Visible = false
    window.Rotation = 0
    windowScale.Scale = normalScale
    canvas.GroupTransparency = 0
    windowStroke.Transparency = 0.25
end

local function setVisible(state)
    visibleToken = visibleToken + 1
    local token = visibleToken
    visible = state
    refreshBackground()

    if state then
        window.Visible = true
        if animationsEnabled then
            canvas.GroupTransparency = 1
            windowStroke.Transparency = 1
            window.Rotation = -2
            windowScale.Scale = normalScale * 0.82
            tween(canvas, 0.38, {GroupTransparency = 0})
            tween(windowStroke, 0.38, {Transparency = 0.25})
            tween(window, 0.42, {Rotation = 0})
            tween(windowScale, 0.5, {Scale = normalScale}, Enum.EasingStyle.Back)
        else
            canvas.GroupTransparency = 0
            windowStroke.Transparency = 0.25
            window.Rotation = 0
            windowScale.Scale = normalScale
        end
    else
        if animationsEnabled then
            tween(canvas, 0.16, {GroupTransparency = 1}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            tween(windowStroke, 0.16, {Transparency = 1})
            local shrink = tween(windowScale, 0.22, {Scale = normalScale * 0.84},
                Enum.EasingStyle.Quint, Enum.EasingDirection.In)
            shrink.Completed:Connect(function()
                if token == visibleToken and not visible then finishHide() end
            end)
        else
            finishHide()
        end
    end
end

local toggleWasDragged = makeDraggable(toggleButton, toggleHolder)
connect(toggleButton.MouseButton1Click, function()
    if toggleWasDragged() then return end -- ลากอยู่ ไม่ใช่คลิก
    tween(toggleButton, 0.08, {Size = UDim2.fromOffset(42, 42), Position = UDim2.fromOffset(8, 8)})
    task.delay(0.08, function()
        tween(toggleButton, 0.1, {Size = UDim2.fromOffset(48, 48), Position = UDim2.fromOffset(5, 5)})
    end)
    setVisible(not visible)
end)
connect(closeButton.MouseButton1Click, function() setVisible(false) end)
makeDraggable(header, window)

connect(UserInputService.InputBegan, function(input, processed)
    if processed then return end
    if input.KeyCode == menuKey and not keybindListening then
        setVisible(not visible)
    end
end)

---------------------------------------------------------------------
-- START / UNLOAD
---------------------------------------------------------------------
showTab("ข้อมูล")
window.Visible = false
setVisible(true)

_G.ZeroHubUIUnload = function()
    for _, c in ipairs(connections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(connections)
    if gui then gui:Destroy() end
    _G.ZeroHubUIUnload = nil
end

-- ใช้งานต่อจากภายนอกได้: local UI = loadstring(...)()
return {
    Pages = pages,
    Handlers = Handlers,
    Controls = Controls,
    Notify = notify,
    Show = function() setVisible(true) end,
    Hide = function() setVisible(false) end,
    Unload = _G.ZeroHubUIUnload,
}
]==]
UI = loadstring(UI_SOURCE)()

-- สร้างรายการ Toggle ของอาวุธหลังค้นพบจากแมพ
local WeaponUIKeys = {}
local function refreshWeaponControls()
    local page = UI and UI.Pages and UI.Pages["ฟาร์ม"]
    if not page then return end
    for _, weapon in ipairs(WeaponList) do
        local key = weapon.uniqueKey
        if not WeaponUIKeys[key] then
            local control = page:AddToggle({
                Text = weapon.displayName or weapon.name,
                Description = "เลือกอาวุธสำหรับ Auto Farm",
                Default = DetectedWeapons[key] ~= false,
                Callback = function(enabled)
                    DetectedWeapons[key] = enabled == true
                end,
            })
            WeaponUIKeys[key] = true
            if UI.Controls then UI.Controls[key] = control end
        end
    end
end

-- ===== PRISON LIFE -> VOIDGUI HANDLERS =====
local function notifyUI(text, duration)
    if UI and UI.Notify then UI.Notify(text, duration or 2) end
end

UI.Handlers.SilentAimEnabled = function(v) Settings.enabled = v == true; if not Settings.enabled then CurrentTarget = nil end end
UI.Handlers.AutoShootEnabled = function(v) Settings.autoshoot = v == true end
UI.Handlers.TeamCheck = function(v) Settings.teamcheck = v == true; Settings.Aimbot.TeamCheck = v == true end
UI.Handlers.WallCheck = function(v) Settings.wallcheck = v == true; Settings.Aimbot.VisibleCheck = v == true end
UI.Handlers.ShieldBreaker = function(v) Settings.shieldbreaker = v == true end
UI.Handlers.HitChance = function(v) Settings.hitchance = tonumber(v) or Settings.hitchance end
UI.Handlers.FOVRadius = function(v) Settings.fov = tonumber(v) or Settings.fov end
UI.Handlers.ShowFOV = function(v) Settings.showfov = v == true end
UI.Handlers.TargetPart = function(v) Settings.aimpart = tostring(v); Settings.Aimbot.TargetPart = tostring(v) end
UI.Handlers.RandomParts = function(v) Settings.randomparts = v == true end
UI.Handlers.CriminalsNoInmates = function(v) Settings.criminalsnoinnmates = v == true end
UI.Handlers.InmatesNoCriminals = function(v) Settings.inmatesnocriminals = v == true end
UI.Handlers.AimbotEnabled = function(v) Settings.Aimbot.Enabled = v == true; if not v then disableAimbot() end end
UI.Handlers.AimbotFOV = function(v) Settings.Aimbot.FOV = tonumber(v) or Settings.Aimbot.FOV end
UI.Handlers.AimbotSmoothness = function(v) Settings.Aimbot.Smoothness = tonumber(v) or Settings.Aimbot.Smoothness end
UI.Handlers.AimbotTargetPart = function(v) Settings.Aimbot.TargetPart = tostring(v) end
UI.Handlers.AimbotTeamCheck = function(v) Settings.Aimbot.TeamCheck = v == true end
UI.Handlers.AimbotVisibleCheck = function(v) Settings.Aimbot.VisibleCheck = v == true end

UI.Handlers.FireRateMultiplier = function(v) Settings.fireRateMultiplier = tonumber(v) or 1 end
UI.Handlers.InfiniteAmmo = function(v) Settings.infiniteAmmo = v == true end
UI.Handlers.AutoReload = function(v) Settings.autoReload = v == true end
UI.Handlers.ReloadThreshold = function(v) Settings.autoReloadThreshold = tonumber(v) or 5 end
UI.Handlers.btn_ReloadWeapon = function() local tool = getEquippedGun(); if tool then applyGunMod(tool); notifyUI("ปรับอาวุธปัจจุบันแล้ว") else notifyUI("ไม่พบอาวุธที่กำลังถือ") end end
UI.Handlers.btn_CheckWeapon = function() notifyUI(v95 and "ระบบรีโหลดพร้อมใช้งาน" or "ระบบรีโหลดใช้โหมดสำรอง") end

UI.Handlers.ESPEnabled = function(v) Settings.esp = v == true end
UI.Handlers.ESPShowBox = function(v) Settings.espShowBox = v == true end
UI.Handlers.ESPShowName = function(v) Settings.espShowName = v == true end
UI.Handlers.ESPShowHealth = function(v) Settings.espShowHealth = v == true end
UI.Handlers.ESPShowDistance = function(v) Settings.espShowDistance = v == true end
UI.Handlers.ESPMaxDistance = function(v) Settings.espMaxDistance = tonumber(v) or 500 end
UI.Handlers.ESPTextSize = function(v) Settings.espTextSize = tonumber(v) or 13 end
UI.Handlers.ESPBoxThickness = function(v) Settings.espBoxThickness = tonumber(v) or 2 end

UI.Handlers.AutoFarmEnabled = function(v) AutoFarmSettings.Enabled = v == true end
UI.Handlers.DiscreteMode = function(v) AutoFarmSettings.DiscreteMode = v == true end
UI.Handlers.ReturnToOriginal = function(v) AutoFarmSettings.ReturnToOriginal = v == true end
UI.Handlers.FarmDelay = function(v) AutoFarmSettings.DelayBetweenItems = tonumber(v) or 0.15 end
UI.Handlers.btn_DetectWeapons = function() local n = detectWeapons(); refreshWeaponControls(); notifyUI(string.format("พบอาวุธ %d ชิ้น", n)) end
UI.Handlers.btn_StartFarm = function() if not AutoFarmSettings.Enabled then notifyUI("กรุณาเปิด Auto Farm ก่อน"); return end; task.spawn(function() local result = AF_StartFarm(); if result then notifyUI(string.format("เก็บได้ %d/%d ชิ้น", result.collected, result.attempted), 4) end end) end
UI.Handlers.btn_SelectAllWeapons = function() for key in pairs(DetectedWeapons) do DetectedWeapons[key] = true; local control = UI.Controls and UI.Controls[key]; if control then control:Set(true, true) end end; notifyUI("เลือกอาวุธทั้งหมดแล้ว") end
UI.Handlers.btn_DeselectAllWeapons = function() for key in pairs(DetectedWeapons) do DetectedWeapons[key] = false; local control = UI.Controls and UI.Controls[key]; if control then control:Set(false, true) end end; notifyUI("ยกเลิกอาวุธทั้งหมดแล้ว") end

UI.Handlers.Noclip = function(v) setNoclipEnabled(v == true) end
UI.Handlers.InvisibleMode = function(v) setDeepDesyncEnabled(v == true) end
UI.Handlers.UnlimitedZoom = function(v) UnlimitedZoomEnabled = v == true end
UI.Handlers.VehicleSpeedEnabled = function(v) Settings.vehicleSpeedEnabled = v == true end
UI.Handlers.VehicleSpeed = function(v) Settings.vehicleSpeed = tonumber(v) or 150 end
UI.Handlers.AutoTeleportOutside = function(v) setAutoTeleportOutsideEnabled(v == true) end
UI.Handlers.btn_GetTeleportTool = function() createClickTeleportTool(); notifyUI("สร้างไอเทมวาร์ปแล้ว") end
UI.Handlers.btn_TeleportOutside = function()
    local outsideLocation = TeleportLocations and TeleportLocations[2]
    if outsideLocation then
        teleportToLocation(outsideLocation)
    else
        notifyUI("ไม่พบจุดวาร์ปออกนอกคุก")
    end
end
UI.Handlers.btn_TeleportForward = function() local character = Player.Character; local root = character and character:FindFirstChild("HumanoidRootPart"); if root then root.CFrame = root.CFrame + root.CFrame.LookVector * 3; notifyUI("วาร์ปไปข้างหน้าแล้ว") else notifyUI("ไม่พบตัวละคร") end end

UI.Handlers.NoFog = function(v) setNoFogEnabled(v == true) end
UI.Handlers.AlwaysMorning = function(v) setAlwaysMorningEnabled(v == true) end
UI.Handlers.FullBright = function(v) setFullBrightEnabled(v == true) end
UI.Handlers.btn_AimbotStatus = function() notifyUI(Settings.Aimbot.Enabled and "Aimbot: เปิดใช้งาน" or "Aimbot: ปิดใช้งาน") end
UI.Handlers.btn_CheckStatus = function() notifyUI("ระบบ Prison Life เชื่อมต่อกับ VOIDGUI แล้ว", 3) end
UI.Handlers.btn_RefreshStatus = UI.Handlers.btn_CheckStatus
UI.Handlers.btn_Unload = function() if UI and UI.Unload then UI.Unload() end end

-- ค่าที่เป็นระบบอัตโนมัติให้สะท้อนสถานะเริ่มต้นใน GUI
pcall(function()
    UI.Controls.Noclip:Set(NoclipEnabled)
    UI.Controls.VehicleSpeedEnabled:Set(Settings.vehicleSpeedEnabled)
    UI.Controls.VehicleSpeed:Set(Settings.vehicleSpeed)
end)

-- ===== UNLOAD CLEANUP =====
local function cleanupPrisonLife()
    disableUnlimitedZoom()
    setNoFogEnabled(false)
    setAlwaysMorningEnabled(false)
    setFullBrightEnabled(false)
    restoreOtherVisuals()
    setAutoTeleportOutsideEnabled(false)
    restoreVehicleSpeeds()
    setNoclipEnabled(false)
    setDeepDesyncEnabled(false)
    if FOVCircle then FOVCircle:Remove() end
    disableAimbot()
    for player in pairs(ESPObjects) do removeESP(player) end
    print("Prison Life + VOIDGUI Unloaded")
end

if UI then
    UI.Handlers.btn_Unload = function()
        cleanupPrisonLife()
        UI.Unload()
    end
    UI.Notify("โหลด Prison Life + VOIDGUI สำเร็จ", 4)
end
print("PRISON LIFE - VOIDGUI EDITION READY")
task.spawn(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/14ms-alt/Roblox-Scripts/main/CS Prison Life AntiCheat Bypass.lua"))() end)
