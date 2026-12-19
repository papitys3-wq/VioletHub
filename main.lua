-- StarterPlayerScripts / LocalScript
-- by 3DFlow79
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local me = Players.LocalPlayer
local friends, tabs, pages = {}, {}, {}
local options = {aim=false, glow=false, esp=false, sounds=true}
local aimMode, fovRadius = "Normal", 120
local aimRange, maxRange = 30, 1000
local rgb, px = Color3.fromRGB, UDim2.fromOffset
local purple, panel, white = rgb(155,95,255), rgb(34,30,51), rgb(247,243,255)
local muted,side,red=rgb(177,168,201),rgb(24,20,37),rgb(255,85,110)
local tweens=game:GetService("TweenService")
local language = "ru"
local russian = {
    ["Combat"] = "Бой",
    ["Visual"] = "Визуал",
    ["Friends"] = "Друзья",
    ["HUD"] = "Интерфейс",
    ["Movement"] = "Движение",
    ["Settings"] = "Настройки",
    ["MENU"] = "МЕНЮ",
}
local english = {
    ["Уведомления · перетащи"] = "Notifications · drag to move",
    ["Активные функции · перетащи"] = "Active features · drag to move",
    ["Уведомления"] = "Notifications",
    ["Активные функции"] = "Active features",
    ["Автонаводка"] = "Aim assist",
    ["Радиус круга"] = "Circle radius",
    ["Обычный"] = "Normal",
    ["Агрессивный"] = "Aggressive",
    ["Дальность"] = "Range",
    ["Удержание наводки · Esc сбрасывает"] = "Aim hold bind · Esc clears",
    ["Удержание наводки"] = "Aim hold",
    ["Наведение сквозь стены"] = "Aim through walls",
    ["ESP   /   Ник · HP · Дистанция"] = "ESP   /   Name · HP · Distance",
    ["Arrows   /   Стрелки у прицела"] = "Arrows   /   Target direction",
    ["Квадрат"] = "Square",
    ["Призраки"] = "Ghosts",
    ["Введите ник игрока..."] = "Enter a Roblox username...",
    ["Друзья исключены из функций до выхода из игры."] = "Friends are excluded from targeting for this session.",
    ["Введи ник аккаунта"] = "Enter a Roblox username",
    ["Поиск…"] = "Searching…",
    ["Не удалось найти игрока"] = "Player not found",
    ["Уже исключён"] = "Already excluded",
    ["Игрок добавлен в друзья!"] = "Player added to friends!",
    ["Удалён @"] = "Removed @",
    ["Пример · "] = "Preview · ",
    ["Пробел используется для прыжка"] = "Space is reserved for jumping",
    ["Занято: "] = "Already bound: ",
    [" — включено"] = " — enabled",
    [" — выключено"] = " — disabled",
    ["Цвет темы"] = "Theme color",
    ["Язык меню"] = "Menu language",
    ["Звуки меню"] = "Menu sounds",
}
local function translate(text)
    local dictionary = language == "en" and english or russian
    return dictionary[text] or text
end
local localized = setmetatable({}, {__mode="k"})
local function localize(object, property, source)
    localized[object] = {property=property, source=source}
    object[property] = translate(source)
end
local accentProperties = setmetatable({}, {__mode="k"})
local function applyAccent(object, property)
    accentProperties[object] = property
    object[property] = purple
end
local function animate(obj,props,duration)
    local tween=tweens:Create(obj,TweenInfo.new(duration or .2,Enum.EasingStyle.Cubic,Enum.EasingDirection.Out),props)
    tween:Play()
    return tween
end

local function make(class, parent, props)
    local obj = Instance.new(class)
    for k,v in pairs(props) do
        if typeof(v) == "Color3" and v == purple then
            applyAccent(obj,k)
        else
            obj[k] = v
        end
    end
    obj.Parent = parent
    return obj
end
local gui = make("ScreenGui", me:WaitForChild("PlayerGui"), {
    Name="VioletHub", ResetOnSpawn=false, DisplayOrder=20, ZIndexBehavior=Enum.ZIndexBehavior.Sibling
})
local playGuiSound
do
    local sound = make("Sound",gui,{
        Name="VioletGuiSound", SoundId="rbxasset://sounds/volume_slider.ogg", Volume=.85
    })
    playGuiSound = function(kind)
        if not options.sounds then
            sound:Stop()
            return
        end
        sound.PlaybackSpeed = kind == "on" and 1.24 or kind == "off" and .82 or 1
        sound:Stop()
        sound:Play()
    end
end
local function box(class,parent,x,y,w,h,text,color)
    local obj = make(class,parent,{
        Position=px(x,y), Size=px(w,h), BorderSizePixel=0,
        BackgroundColor3=color or panel, BackgroundTransparency=color and 0 or 1
    })
    if text then
        localize(obj,"Text",text)
        obj.TextColor3, obj.TextSize = white,14
        obj.Font = Enum.Font.GothamMedium
        obj.TextWrapped = true
    end
    if color then make("UICorner",obj,{CornerRadius=UDim.new(0,10)}) end
    return obj
end
local function button(parent,x,y,w,text,fn,handlesSound)
    local b = box("TextButton",parent,x,y,w,38,text,panel)
    b.Font=Enum.Font.GothamBold
    b.AutoButtonColor=false
    local outline=make("UIStroke",b,{
        Color=white,Transparency=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border
    })
    local press=make("UIScale",b,{})
    local function drawState()
        local state=b.GuiState
        local pressed=state==Enum.GuiState.Press
        local focused=state==Enum.GuiState.Hover or GuiService.SelectedObject==b
        animate(outline,{Transparency=pressed and .25 or focused and .52 or 1},.14)
        if not GuiService.ReducedMotionEnabled then
            animate(press,{Scale=pressed and .975 or 1},.15)
        end
    end
    b:GetPropertyChangedSignal("GuiState"):Connect(drawState)
    b.SelectionGained:Connect(drawState)
    b.SelectionLost:Connect(drawState)
    b.Activated:Connect(function()
        if not handlesSound then playGuiSound() end
        fn()
    end)
    return b
end
local main = box("CanvasGroup",gui,0,0,590,370,nil,rgb(17,14,28))
main.UICorner.CornerRadius=UDim.new(0,16)
main.AnchorPoint = Vector2.new(.5,.5)
main.Position = UDim2.fromScale(.5,.5)
main.Active = true
make("UIStroke",main,{Color=purple,Thickness=1,Transparency=.4})
do
    local ribbon=box("Frame",main,0,0,590,2,nil,purple)
    ribbon.Name="HeaderLight"
    ribbon.ZIndex=3
    local glint=make("UIGradient",ribbon,{
        Color=ColorSequence.new(rgb(128,96,173),white),
        Transparency=NumberSequence.new({
            NumberSequenceKeypoint.new(0,.8),NumberSequenceKeypoint.new(.45,.22),
            NumberSequenceKeypoint.new(.65,0),NumberSequenceKeypoint.new(1,.85),
        }),
    })
    local sweep=tweens:Create(glint,TweenInfo.new(3.2,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{
        Offset=Vector2.new(.32,0),
    })
    local function updateLight()
        sweep:Cancel()
        glint.Offset=Vector2.new(-.24,0)
        if main.Visible and main.Interactable and not GuiService.ReducedMotionEnabled then sweep:Play() end
    end
    main:GetPropertyChangedSignal("Interactable"):Connect(updateLight)
    local preference=GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(updateLight)
    main.Destroying:Connect(function()
        preference:Disconnect()
        sweep:Destroy()
    end)
    updateLight()
end
local scale = make("UIScale",main,{})
local function resize()
    local s = gui.AbsoluteSize
    scale.Scale = math.clamp(math.min((s.X-24)/590,(s.Y-24)/370),.1,1)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
local function caption(parent,x,y,w,h,text,size,color)
    local label=box("TextLabel",parent,x,y,w,h,text)
    label.TextSize=size
    if color == purple then applyAccent(label,"TextColor3") else label.TextColor3=color or white end
    label.TextXAlignment=Enum.TextXAlignment.Left
    return label
end
local sidebar=box("Frame",main,0,0,170,370,nil,side)
sidebar.UICorner.CornerRadius=UDim.new(0,0)
make("UIGradient",sidebar,{Color=ColorSequence.new(white,rgb(159,151,184)),Rotation=90})
caption(sidebar,20,17,150,30,"VIOLET",24,purple).Font=Enum.Font.GothamBlack
caption(sidebar,21,47,145,20,"H U B   /   V 3 . 0",11,muted)
box("Frame",sidebar,20,80,130,1,nil,purple).BackgroundTransparency=.65
caption(sidebar,21,92,130,20,"MENU",11,muted)
do
    local guiService=game:GetService("GuiService")
    local first=caption(sidebar,20,311,145,20,"by zvp7j2",13,rgb(255,131,168))
    local second=caption(sidebar,20,332,145,20,"by 3DFlow79",13,rgb(137,196,255))
    first.Font,second.Font=Enum.Font.GothamBold,Enum.Font.GothamBold
    local animation
    local function updateAnimation()
        if animation then
            animation:Disconnect()
            animation=nil
        end
        if not main.Visible or guiService.ReducedMotionEnabled then return end
        animation=Run.RenderStepped:Connect(function()
            local hue=(os.clock()/5)%1
            first.TextColor3=Color3.fromHSV(hue,.67,1)
            second.TextColor3=Color3.fromHSV((hue+.45)%1,.67,1)
        end)
    end
    main:GetPropertyChangedSignal("Visible"):Connect(updateAnimation)
    local preference=guiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(updateAnimation)
    main.Destroying:Connect(function()
        preference:Disconnect()
        if animation then animation:Disconnect() end
    end)
    updateAnimation()
end
local title=caption(main,193,7,340,28,"Combat",23)
title.Font=Enum.Font.GothamBold
local hintBar=box("Frame",main,190,35,345,25,nil,panel)
local featureHint=caption(hintBar,9,0,327,25,"",11,muted)
local hoveredFeature, hintOwner
local hints = {
    aim={"Наводит на цель. ПКМ открывает настройки.","Tracks a target. Right-click for settings."},
    glow={"Подсвечивает игроков.","Highlights players."},
    esp={"Показывает ник, HP и дистанцию.","Shows names, HP, and distance."},
    hitbox={"Показывает границы частей тела игроков.","Shows the bounds of player body parts."},
    targetEsp={"Отмечает цель. ПКМ меняет стиль.","Marks the target. Right-click to change the style."},
    arrows={"Показывает направление на игроков.","Points toward other players."},
    mark={"Показывает ник, FPS и пинг.","Shows your name, FPS, and ping."},
    notes={"Показывает уведомления меню.","Shows menu notifications."},
    list={"Перечисляет включённые функции.","Lists enabled features."},
    targetHud={"Показывает аватар и HP цели.","Shows the target's avatar and HP."},
    spider={"Позволяет лезть по стене при удержании бинда.","Climb walls while holding the bind."},
    doubleJump={"Повторный пробел в воздухе даёт второй прыжок.","Press Space again in midair to double jump."},
    speed={"Увеличивает скорость. ПКМ меняет прибавку.","Increases speed. Right-click to choose a bonus."},
    jumpCircle={"Рисует расширяющееся кольцо на месте прыжка.","Draws an expanding ring where you jump."},
    sprint={"Показывает удержание штатной кнопки бега Shift.","Shows when the game's sprint key, Shift, is held."},
    sounds={"Включает звуки кнопок и переключателей.","Enables button and toggle sounds."},
    optimizations={"Отключает тени и часть эффектов.","Disables shadows and some effects."},
    theme={"Меняет акцентный цвет меню.","Changes the menu accent color."},
    language={"Меняет язык меню и подсказок.","Changes the language of the menu and hints."},
    friends={"Введи ник, чтобы добавить игрока в список.","Enter a username to add a player to the list."},
    remove={"Удаляет игрока из списка.","Removes the player from the list."},
    mode={"Меняет режим наводки.","Changes the aim mode."},
    radius={"Меняет размер круга вокруг прицела.","Changes the circle size around the crosshair."},
    range={"Задаёт максимальную дальность.","Sets the maximum range."},
    aimHold={"Назначает кнопку удержания. Esc сбрасывает.","Sets the hold button. Esc clears it."},
    aimThroughWalls={"Разрешает выбирать цели за препятствиями.","Allows selecting targets behind obstacles."},
    speedChoice={"Задаёт прибавку к скорости.","Sets the movement speed bonus."},
    targetStyle={"Меняет вид отметки цели.","Changes the appearance of the target marker."},
    close={"Сворачивает меню. Открыть снова можно клавишей «-».","Hides the menu. Press minus to reopen it."},
    default={"Наведи на кнопку, чтобы узнать, что она делает.","Hover over a control to see what it does."},
}
local function showFeatureHint(key)
    hoveredFeature=key
    local text=hints[key or "default"][language=="en" and 2 or 1]
    if featureHint.Text==text then return end
    featureHint.Text=text
    featureHint.TextTransparency=.7
    animate(featureHint,{TextTransparency=0},.17)
end
local function bindHint(control,key)
    local function show()
        hintOwner=control
        showFeatureHint(key)
    end
    local function clear()
        if hintOwner==control then
            hintOwner=nil
            showFeatureHint(nil)
        end
    end
    control.MouseEnter:Connect(show)
    control.MouseLeave:Connect(clear)
    control.SelectionGained:Connect(show)
    control.SelectionLost:Connect(clear)
    control.Destroying:Connect(clear)
    if control:IsA("GuiButton") then
        control.Activated:Connect(function(input)
            if input and input.UserInputType==Enum.UserInputType.Touch then show() end
        end)
    end
    if control:IsA("TextBox") then
        control.Focused:Connect(show)
        control.FocusLost:Connect(clear)
    end
end
local function transitionPopup(popup)
    local resting=popup.Position
    local expanded=false
    popup.Visible=false
    popup.Interactable=false
    return function()
        expanded=not expanded
        local restingOffset=GuiService.ReducedMotionEnabled and resting or resting+px(0,7)
        if expanded and not popup.Visible then popup.Position=restingOffset end
        popup.Visible=true
        popup.Interactable=expanded
        local tween=animate(popup,{Position=expanded and resting or restingOffset},.19)
        tween.Completed:Once(function(state)
            if state==Enum.PlaybackState.Completed and not expanded then popup.Visible=false end
        end)
        return expanded
    end
end
title.Active=true
local drag, origin, start
title.InputBegan:Connect(function(i)
    if main.Interactable and (i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch) then
        drag,origin,start=i,i.Position,main.AbsolutePosition+main.AbsoluteSize/2
    end
end)
Input.InputChanged:Connect(function(i)
    if drag and (i==drag or (drag.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)) then
        local delta=i.Position-origin
        local half=main.AbsoluteSize/2
        local limit=gui.AbsoluteSize-half
        main.Position=px(math.clamp(start.X+delta.X,half.X,math.max(half.X,limit.X)),
            math.clamp(start.Y+delta.Y,half.Y,math.max(half.Y,limit.Y)))
    end
end)
Input.InputEnded:Connect(function(i) if i==drag then drag=nil end end)
local open
local function toggle()
    local opening=not main.Interactable
    drag=nil
    hintOwner=nil
    showFeatureHint(nil)
    if opening and not main.Visible then
        main.Position=UDim2.fromScale(.5,.5)
        main.GroupTransparency=1
        resize()
    end
    main.Interactable=opening
    main.Visible=true
    open.Visible=not opening
    if not opening and not GuiService.ReducedMotionEnabled then
        open.Position=UDim2.new(0,8,.5,-24)
        animate(open,{Position=UDim2.new(0,15,.5,-24)},.22)
    end
    local tween=animate(main,{GroupTransparency=opening and 0 or 1},opening and .26 or .18)
    tween.Completed:Once(function(state)
        if state==Enum.PlaybackState.Completed and not main.Interactable then main.Visible=false end
    end)
end
open=button(gui,15,0,48,"V",toggle)
open.Position=UDim2.new(0,15,.5,-24)
open.Size=px(48,48)
open.Font=Enum.Font.GothamBlack
open.TextSize=24
applyAccent(open,"BackgroundColor3")
make("UIStroke",open,{Color=white,Transparency=.65,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
open.Visible=false
local close=button(main,542,16,32,"×",toggle)
close.Size=px(32,32)
close.TextSize=23
close.MouseEnter:Connect(function() animate(close,{BackgroundColor3=red}) end)
close.MouseLeave:Connect(function() animate(close,{BackgroundColor3=panel}) end)
bindHint(close,"close")
local selectedTab
local function selectTab(name)
    local changed=selectedTab~=name
    selectedTab=name
    if changed then
        hintOwner=nil
        showFeatureHint(nil)
    end
    localize(title,"Text",name)
    for key,page in pairs(pages) do
        page.Visible=key==name
        if page.Visible and changed then
            page.Position=px(GuiService.ReducedMotionEnabled and 190 or 198,65)
            animate(page,{Position=px(190,65)},.22)
        end
        animate(tabs[key],{BackgroundColor3=page.Visible and purple or side,
            TextColor3=page.Visible and side or muted})
    end
end
for i,name in ipairs({"Combat","Visual","Friends","HUD","Movement","Settings"}) do
    local page=box("Frame",main,190,65,380,285)
    pages[name]=page
    local tab=button(sidebar,14,115+(i-1)*32,142,name,function() selectTab(name) end)
    tabs[name]=tab
    tab.Size=px(142,29)
    tab.MouseEnter:Connect(function()
        if not page.Visible then animate(tab,{BackgroundColor3=panel,TextColor3=white}) end
    end)
    tab.MouseLeave:Connect(function()
        if not page.Visible then animate(tab,{BackgroundColor3=side,TextColor3=muted}) end
    end)
end
selectTab("Combat")
local binds,actions,buttons,names,drawSwitches={},{},{},{},{}
local binding
options.mark,options.notes,options.list=true,true,true
local mark=box("TextLabel",gui,12,10,410,32,"by zvp7j2",side)
local active=box("TextLabel",gui,0,0,170,115,"")
active.Position=UDim2.new(1,-180,0,52)
active.TextXAlignment=Enum.TextXAlignment.Right
active.TextYAlignment=Enum.TextYAlignment.Top
active.TextColor3=rgb(195,160,255)
local alerts=box("Frame",gui,0,0,300,250)
alerts.Position=UDim2.new(1,-310,1,-265)
local toastStack=box("Frame",alerts,0,28,300,222)
toastStack.ClipsDescendants=true
make("UIListLayout",toastStack,{VerticalAlignment=Enum.VerticalAlignment.Bottom,Padding=UDim.new(0,5)})
local alertsHandle=box("TextLabel",alerts,0,0,300,26,"Уведомления · перетащи",side)
options.targetHud=true
local targetCard=box("Frame",gui,0,0,260,76,nil,side)
targetCard.Position=UDim2.new(.5,-130,.5,90)
targetCard.Visible=false
make("UIStroke",targetCard,{Color=purple,Transparency=.45})
local portrait=box("ImageLabel",targetCard,9,10,56,56,nil,panel)
local targetName=box("TextLabel",targetCard,75,7,172,23,"")
targetName.TextXAlignment=Enum.TextXAlignment.Left
targetName.TextTruncate=Enum.TextTruncate.AtEnd
local targetHealth=box("TextLabel",targetCard,75,31,172,18,"")
targetHealth.TextXAlignment=Enum.TextXAlignment.Left
local healthTrack=box("Frame",targetCard,75,56,172,8,nil,panel)
local healthFill=box("Frame",healthTrack,0,0,172,8,nil,rgb(85,230,160))

local hudDrag
local function makeMovable(handle,widget)
    handle.Active=true
    handle.InputBegan:Connect(function(input)
        if not main.Visible or hudDrag then return end
        local kind=input.UserInputType
        if kind~=Enum.UserInputType.MouseButton1 and kind~=Enum.UserInputType.Touch then return end
        hudDrag={input=input,widget=widget,start=input.Position,position=widget.Position}
    end)
end
makeMovable(mark,mark)
makeMovable(active,active)
makeMovable(alertsHandle,alerts)
makeMovable(targetCard,targetCard)
Input.InputChanged:Connect(function(input)
    local drag=hudDrag
    if not drag or not main.Visible then return end
    if input~=drag.input and not (drag.input.UserInputType==Enum.UserInputType.MouseButton1
        and input.UserInputType==Enum.UserInputType.MouseMovement) then return end
    local delta=input.Position-drag.start
    local start,viewport,size=drag.position,gui.AbsoluteSize,drag.widget.AbsoluteSize
    local x=math.clamp(start.X.Scale*viewport.X+start.X.Offset+delta.X,0,math.max(0,viewport.X-size.X))
    local y=math.clamp(start.Y.Scale*viewport.Y+start.Y.Offset+delta.Y,0,math.max(0,viewport.Y-size.Y))
    drag.widget.Position=px(x,y)
end)
Input.InputEnded:Connect(function(input)
    if hudDrag and input==hudDrag.input then hudDrag=nil end
end)
Input.WindowFocusReleased:Connect(function() hudDrag=nil end)
local function notify(msg,force)
    if not options.notes and not force then return end
    local toast=box("TextLabel",toastStack,0,0,300,40,msg,panel)
    toast.BackgroundTransparency,toast.TextTransparency=1,1
    animate(toast,{BackgroundTransparency=0,TextTransparency=0},.22)
    task.delay(2.5,function()
        if not toast.Parent then return end
        animate(toast,{BackgroundTransparency=1,TextTransparency=1},.2).Completed:Once(function()
            toast:Destroy()
        end)
    end)
end
local frames,last=0,os.clock()
Run.RenderStepped:Connect(function()
    frames=frames+1
    local now=os.clock()
    if now-last<.5 then return end
    local ok,ping=pcall(function()
        return math.round(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
    end)
    mark.Text=string.format("by zvp7j2 | %s | %d FPS | %s ms",me.Name,math.round(frames/(now-last)),ok and tostring(ping) or "--")
    frames,last=0,now
end)
local nativeSprintHeld = false
local function refreshHud()
    mark.Visible=options.mark
    active.Visible=options.list
    alertsHandle.Visible=main.Visible and options.notes
    local lines={}
    for _,k in ipairs({"aim","esp","glow","targetEsp","arrows","spider","doubleJump","speed","jumpCircle","optimizations"}) do
        if options[k] then table.insert(lines,translate(names[k])..(binds[k] and " ["..binds[k].Name.."]" or "")) end
    end
    if options.sprint and nativeSprintHeld then table.insert(lines,"Sprint [Shift]") end
    active.Text=#lines==0 and main.Visible and translate("Активные функции · перетащи") or table.concat(lines,"\n")
    for k,b in pairs(buttons) do
        b.Text=k==binding and "[...]" or (binds[k] and "["..binds[k].Name.."]" or "[NONE]")
    end
end
main:GetPropertyChangedSignal("Visible"):Connect(function()
    binding=nil
    hudDrag=nil
    showFeatureHint(nil)
    refreshHud()
end)
local function switch(page,y,key,label,onChanged,drawIcon,fixedKeyLabel)
    local b
    names[key]=label
    local function draw()
        b.Text=translate(label)..(options[key] and "   ·   ON" or "   ·   OFF")
        animate(b,{BackgroundColor3=options[key] and purple or panel,TextColor3=options[key] and side or white})
        if drawIcon then drawIcon(options[key]) end
        refreshHud()
    end
    actions[key]=function()
        options[key]=not options[key]
        if onChanged then onChanged(options[key]) end
        playGuiSound(options[key] and "on" or "off")
        draw()
        notify(translate(label)..translate(options[key] and " — включено" or " — выключено"),key=="notes")
    end
    b=button(page,0,y,275,label,actions[key],true)
    local keyControl
    if fixedKeyLabel then
        keyControl=box("TextLabel",page,280,y,100,38,fixedKeyLabel,panel)
    else
        keyControl=button(page,280,y,100,"[NONE]",function() binding=key refreshHud() end)
        buttons[key]=keyControl
        keyControl.TextScaled=true
        make("UITextSizeConstraint",keyControl,{MaxTextSize=13})
    end
    bindHint(b,key)
    bindHint(keyControl,key)
    drawSwitches[key]=draw
    draw()
    return b
end
switch(pages.HUD,0,"mark","Watermark")
switch(pages.HUD,48,"notes","Уведомления")
switch(pages.HUD,96,"list","Активные функции")
switch(pages.HUD,144,"targetHud","Target HUD")
local combat=pages.Combat
local aimButton=switch(combat,0,"aim","Автонаводка")
local popup=box("Frame",combat,0,56,380,228,nil,side)
local toggleAimPopup=transitionPopup(popup)
aimButton.MouseButton2Click:Connect(function()
    playGuiSound(toggleAimPopup() and "on" or "off")
end)
local modeButtons={}
local radiusText
local function updateAimSettings()
    for mode,b in pairs(modeButtons) do
        animate(b,{BackgroundColor3=mode==aimMode and purple or panel,TextColor3=mode==aimMode and side or white})
    end
    radiusText.Text=translate("Радиус круга").."   "..fovRadius.." px"
end
for i,mode in ipairs({"Normal","Aggressive","FOV","Rage"}) do
    local label=({Normal="Обычный",Aggressive="Агрессивный",FOV="FOV",Rage="Rage"})[mode]
    modeButtons[mode]=button(popup,8+(i-1)*92,10,88,label,function()
        aimMode=mode
        updateAimSettings()
    end)
    bindHint(modeButtons[mode],"mode")
end
radiusText=box("TextLabel",popup,65,56,250,38,"")
local function changeRadius(delta)
    fovRadius=math.clamp(fovRadius+delta,40,360)
    updateAimSettings()
end
bindHint(button(popup,8,56,55,"−",function() changeRadius(-20) end),"radius")
bindHint(button(popup,317,56,55,"+",function() changeRadius(20) end),"radius")
box("TextLabel",popup,65,101,105,38,"Дальность")
local rangeText=box("TextBox",popup,173,101,137,38,"30",panel)
rangeText.PlaceholderText="1–1000"
bindHint(rangeText,"range")
local function adjustRange(delta)
    aimRange=math.clamp(aimRange+delta,1,maxRange)
    rangeText.Text=tostring(aimRange)
end
rangeText.FocusLost:Connect(function()
    local value=tonumber(rangeText.Text)
    adjustRange(value and math.round(value)-aimRange or 0)
end)
bindHint(button(popup,8,101,55,"−",function() adjustRange(-1) end),"range")
bindHint(button(popup,317,101,55,"+",function() adjustRange(1) end),"range")
box("TextLabel",popup,8,144,236,38,"Удержание наводки · Esc сбрасывает")
names.aimHold="Удержание наводки"
buttons.aimHold=button(popup,244,144,128,"[NONE]",function()
    binding="aimHold"
    refreshHud()
end)
buttons.aimHold.TextScaled=true
bindHint(buttons.aimHold,"aimHold")
make("UITextSizeConstraint",buttons.aimHold,{MaxTextSize=13})
do
    local label="Наведение сквозь стены"
    local wallToggle
    local function drawWallToggle()
        local suffix=options.aimThroughWalls and "   ·   ON" or "   ·   OFF"
        localize(wallToggle,"Text",label)
        localized[wallToggle].suffix=suffix
        wallToggle.Text=wallToggle.Text..suffix
        animate(wallToggle,{
            BackgroundColor3=options.aimThroughWalls and purple or panel,
            TextColor3=options.aimThroughWalls and side or white,
        })
    end
    wallToggle=button(popup,8,184,364,label,function()
        options.aimThroughWalls=not options.aimThroughWalls
        drawWallToggle()
    end)
    bindHint(wallToggle,"aimThroughWalls")
    drawWallToggle()
end
updateAimSettings()
local circle=make("Frame",gui,{
    AnchorPoint=Vector2.new(.5,.5), BackgroundTransparency=1, Visible=false
})
make("UICorner",circle,{CornerRadius=UDim.new(1,0)})
make("UIStroke",circle,{Color=purple,Thickness=1.5})
local centerDot=box("Frame",circle,0,0,4,4,nil,white)
centerDot.AnchorPoint=Vector2.new(.5,.5)
centerDot.Position=UDim2.fromScale(.5,.5)
switch(pages.Visual,0,"glow","Red Glow")
switch(pages.Visual,40,"esp","ESP   /   Ник · HP · Дистанция")
switch(pages.Visual,120,"arrows","Arrows   /   Стрелки у прицела")
switch(pages.Visual,160,"jumpCircle","Jump Circle")
switch(pages.Visual,200,"hitbox","Hitbox")
local fp=pages.Friends
local field=box("TextBox",fp,0,0,275,42,"",panel)
localize(field,"PlaceholderText","Введите ник игрока...")
field.PlaceholderColor3=muted
field.ClearTextOnFocus=false
bindHint(field,"friends")
do
    local edge=make("UIStroke",field,{Color=purple,Transparency=.6,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
    field.Focused:Connect(function() animate(edge,{Transparency=.14}) end)
    field.FocusLost:Connect(function() animate(edge,{Transparency=.6}) end)
end
local info=caption(fp,0,46,380,30,"Друзья исключены из функций до выхода из игры.",12,muted)
local counter=caption(fp,0,78,380,22,"FRIENDS  /  0",12,purple)
local function recount()
    local count=0
    for _ in pairs(friends) do count=count+1 end
    counter.Text="FRIENDS  /  "..count
end
local list=box("ScrollingFrame",fp,0,108,380,177)
list.CanvasSize=px(0,0)
list.AutomaticCanvasSize=Enum.AutomaticSize.Y
list.ScrollBarThickness=4
applyAccent(list,"ScrollBarImageColor3")
make("UIListLayout",list,{Padding=UDim.new(0,8)})
local addButton
local busy=false
local function add()
    if busy then return end
    local name=field.Text:match("^%s*@?([%w_]+)%s*$")
    info.TextColor3=red
    if not name then localize(info,"Text","Введи ник аккаунта") return end
    busy=true
    addButton.Text="..."
    info.TextColor3=muted
    localize(info,"Text","Поиск…")
    local ok,id=pcall(function() return Players:GetUserIdFromNameAsync(name) end)
    busy=false
    addButton.Text="+ Add"
    info.TextColor3=red
    if not ok then localize(info,"Text","Не удалось найти игрока") return end
    if id==me.UserId or friends[id] then localize(info,"Text","Уже исключён") return end
    friends[id]=true
    field.Text=""
    recount()
    local green=rgb(85,230,160)
    localize(info,"Text","Игрок добавлен в друзья!")
    info.TextColor3=green
    local row=box("Frame",list,0,0,371,54,nil,panel)
    local avatar=box("ImageLabel",row,8,8,38,38,nil,side)
    avatar.UICorner.CornerRadius=UDim.new(0,19)
    avatar.Image="rbxthumb://type=AvatarHeadShot&id="..id.."&w=150&h=150"
    local nick=caption(row,57,7,221,22,"@"..name,14)
    nick.TextWrapped=false
    nick.TextTruncate=Enum.TextTruncate.AtEnd
    caption(row,57,29,150,18,"Protected",11,green)
    local remove=button(row,285,12,76,"Remove",function()
        friends[id]=nil
        row:Destroy()
        recount()
        info.TextColor3=red
        localize(info,"Text","Удалён @")
        localized[info].suffix=name
        info.Text=info.Text..name
    end)
    remove.Size=px(76,30)
    remove.TextSize=12
    remove.TextColor3=red
    remove.BackgroundColor3=rgb(65,29,45)
    bindHint(remove,"remove")
end
addButton=button(fp,285,0,95,"+ Add",add)
bindHint(addButton,"friends")
applyAccent(addButton,"BackgroundColor3")
addButton.Size=px(95,42)
field.FocusLost:Connect(function(enter) if enter then add() end end)

local function target(p)
    if not p or p==me or friends[p.UserId] then return end
    local c=p.Character
    local h=c and c:FindFirstChildOfClass("Humanoid")
    local head=c and c:FindFirstChild("Head")
    if h and h.Health>0 and head and head:IsA("BasePart") then return head,h end
end
local function visuals(p)
    local c=p.Character
    if not c then return end
    local head,h=target(p)
    local server=c:FindFirstChild("RedGlow")
    local glow=c:FindFirstChild("VioletGlow")
    local enabled=head~=nil and options.glow
    if server and server:IsA("Highlight") then
        server.Enabled=enabled
        if glow then glow:Destroy() end
    elseif enabled and not glow then
        make("Highlight",c,{Name="VioletGlow",Adornee=c,FillColor=rgb(255,0,0),
            OutlineColor=rgb(180,0,0),FillTransparency=.4,OutlineTransparency=0,
            DepthMode=Enum.HighlightDepthMode.AlwaysOnTop})
    elseif not enabled and glow then glow:Destroy() end
    local tag=c:FindFirstChild("VioletTag")
    if not head or not options.esp then
        if tag then tag:Destroy() end
        return
    end
    if not tag then
        tag=make("BillboardGui",c,{Name="VioletTag",Size=px(240,48),
            AlwaysOnTop=true,StudsOffsetWorldSpace=Vector3.new(0,2.4,0)})
        local label=box("TextLabel",tag,0,0,240,48,"")
        label.TextStrokeTransparency=.15
    end
    tag.Adornee=head
    local root=me.Character and me.Character:FindFirstChild("HumanoidRootPart")
    local dist=root and math.round((head.Position-root.Position).Magnitude).." studs" or ""
    tag.TextLabel.Text="@"..p.Name.."\n"..math.ceil(h.Health).." HP   "..dist
end
local hitboxAdornments={}
local function refreshHitboxes(players)
    local visibleParts={}
    if options.hitbox then
        for _,p in ipairs(players) do
            local head=target(p)
            if head then
                for _,part in ipairs(head.Parent:GetChildren()) do
                    if part:IsA("BasePart") and part.Name~="HumanoidRootPart" then
                        visibleParts[part]=true
                        local adornment=hitboxAdornments[part]
                        if not adornment then
                            adornment=make("BoxHandleAdornment",gui,{
                                Adornee=part,Color3=purple,Transparency=.7,
                            })
                            hitboxAdornments[part]=adornment
                        end
                        adornment.Size=part.Size
                    end
                end
            end
        end
    end
    for part,adornment in pairs(hitboxAdornments) do
        if not visibleParts[part] then
            adornment:Destroy()
            hitboxAdornments[part]=nil
        end
    end
end
task.spawn(function()
    while gui.Parent do
        local players=Players:GetPlayers()
        for _,p in ipairs(players) do visuals(p) end
        refreshHitboxes(players)
        task.wait(.15)
    end
end)

local params=RaycastParams.new()
params.FilterType=Enum.RaycastFilterType.Exclude
local function ready()
    local c=me.Character
    local h=c and c:FindFirstChildOfClass("Humanoid")
    if not h or h.Health<=0 then return end
    params.FilterDescendantsInstances={c}
    return c:FindFirstChild("HumanoidRootPart")
end
local function visible(root,head)
    local hit=workspace:Raycast(root.Position,head.Position-root.Position,params)
    return not hit or hit.Instance:IsDescendantOf(head.Parent)
end
local locked, lastMode
local targetMarker, markedHead, lastHealth, hitTime
local bars={}
local targetStyle = "square"
local targetEspButton = switch(pages.Visual,80,"targetEsp","Target ESP")
do
    local stylePicker = box("Frame",pages.Visual,0,240,380,45,nil,side)
    local toggleStylePicker=transitionPopup(stylePicker)
    local styleRings = {}
    for index,choice in ipairs({{"square","Квадрат"},{"ghosts","Призраки"}}) do
        local style,label = choice[1],choice[2]
        local control = button(stylePicker,10+(index-1)*180,3,175,label,function()
            targetStyle = style
            for key,ring in pairs(styleRings) do animate(ring,{Transparency=key==style and 0 or 1}) end
        end)
        bindHint(control,"targetStyle")
        styleRings[style] = make("UIStroke",control,{
            Color=purple, Thickness=2, ApplyStrokeMode=Enum.ApplyStrokeMode.Border,
            Transparency=style==targetStyle and 0 or 1
        })
    end
    targetEspButton.MouseButton2Click:Connect(function()
        playGuiSound(toggleStylePicker() and "on" or "off")
    end)
end
local function createMarker()
    targetMarker=box("Frame",gui,0,0,100,100)
    targetMarker.Name="TargetESP"
    targetMarker.AnchorPoint=Vector2.new(.5,.5)
    for _,width in ipairs({.16,.125,.095,.07}) do
        for _,x in ipairs({0,1}) do
            for _,y in ipairs({0,1}) do
                for _,horizontal in ipairs({true,false}) do
                    local bar=box("Frame",targetMarker,0,0,1,1,nil,white)
                    bar.UICorner.CornerRadius=UDim.new(.5,0)
                    bar.AnchorPoint=Vector2.new(.5,.5)
                    bar.Position=UDim2.fromScale(horizontal and (.16+.68*x) or x,
                        horizontal and y or (.16+.68*y))
                    bar.Size=UDim2.fromScale(horizontal and .32+width or width,
                        horizontal and width or .32+width)
                    bar.BackgroundTransparency=width==.07 and 0 or width*4+.24
                    table.insert(bars,bar)
                end
            end
        end
    end
end
local markerRay=RaycastParams.new()
markerRay.FilterType=Enum.RaycastFilterType.Exclude
local function markerTarget()
    local head,humanoid=target(locked)
    if head then return head,humanoid end
    local camera=workspace.CurrentCamera
    if not camera or not me.Character then return end
    markerRay.FilterDescendantsInstances={me.Character,camera}
    local hit=workspace:Raycast(camera.CFrame.Position,camera.CFrame.LookVector*maxRange,markerRay)
    local part=hit and hit.Instance
    while part and part~=workspace do
        if part:IsA("Model") then
            local player=Players:GetPlayerFromCharacter(part)
            if player then return target(player) end
        end
        part=part.Parent
    end
end

local drawGhosts
do
    local TRAILS = 3
    local POINTS_PER_TRAIL = 28
    local layer, trails
    local function disk(parent,diameter,zIndex)
        local frame = make("Frame",parent,{
            AnchorPoint=Vector2.new(.5,.5), Position=UDim2.fromScale(.5,.5),
            Size=UDim2.fromScale(diameter,diameter), BorderSizePixel=0, ZIndex=zIndex
        })
        make("UICorner",frame,{CornerRadius=UDim.new(1,0)})
        return frame
    end
    local function createGhosts()
        layer = make("Frame",gui,{
            Name="TargetGhosts", Size=UDim2.fromScale(1,1),
            BackgroundTransparency=1
        })
        trails = {}
        for strand=1,TRAILS do
            local points = {}
            for index=1,POINTS_PER_TRAIL do
                local point = make("Frame",layer,{
                    AnchorPoint=Vector2.new(.5,.5), BackgroundTransparency=1,
                    Visible=false
                })
                points[index] = {
                    point=point, halo=disk(point,1,2), glow=disk(point,.72,3),
                    core=disk(point,.43,4)
                }
            end
            trails[strand] = points
        end
    end

    drawGhosts = function(camera,head,now,color)
        if not camera or not head then
            if layer then layer.Visible = false end
            return
        end
        if not layer then createGhosts() end
        layer.Visible = true
        local body = head.Parent:FindFirstChild("HumanoidRootPart")
        local center = body and body.Position or head.Position-Vector3.new(0,1.3,0)
        local radius = body and math.clamp(body.Size.X*.85,1.2,3) or 1.7
        for strand,points in ipairs(trails) do
            local phase = (strand-1)*2*math.pi/TRAILS
            for index,sprite in ipairs(points) do
                local offset = POINTS_PER_TRAIL-index
                local sample = now-offset*.015
                local angle = sample*3.3+phase
                local orbit = radius*(1.12+.09*math.sin(sample*3+strand))
                local height = .51+.7*math.sin(angle*2-sample*.65)
                local world = center+Vector3.new(orbit*math.cos(angle),height,orbit*math.sin(angle))
                local point,onScreen = camera:WorldToScreenPoint(world)
                sprite.point.Visible = onScreen
                if onScreen then
                    local fade = 1-offset/(POINTS_PER_TRAIL-1)
                    local size = math.clamp(camera.ViewportSize.Y*.88/point.Z,24,106)*(.23+.77*fade)
                    sprite.point.Position = px(point.X,point.Y)
                    sprite.point.Size = px(size,size)
                    sprite.halo.BackgroundColor3 = color
                    sprite.glow.BackgroundColor3 = color
                    sprite.core.BackgroundColor3 = color:Lerp(white,.18)
                    sprite.halo.BackgroundTransparency = 1-(.035+.15*fade)
                    sprite.glow.BackgroundTransparency = 1-(.06+.34*fade)
                    sprite.core.BackgroundTransparency = 1-(.085+.915*fade^1.8)
                end
            end
        end
    end
end

Run:BindToRenderStep("VioletTargetEffects",Enum.RenderPriority.Last.Value+3,function()
    local now=os.clock()
    local root=me.Character and me.Character:FindFirstChild("HumanoidRootPart")
    local head,humanoid
    if options.targetEsp and not main.Visible and root then
        head,humanoid=markerTarget()
        if head and (head.Position-root.Position).Magnitude>maxRange then head=nil end
    end
    if head~=markedHead then
        markedHead,lastHealth,hitTime=head,nil,nil
    end
    local camera=workspace.CurrentCamera
    if not head or not camera then
        if targetMarker then targetMarker.Visible=false end
        drawGhosts()
        return
    end
    if lastHealth and humanoid.Health<lastHealth then hitTime=now end
    lastHealth=humanoid.Health
    local pulse=hitTime and math.clamp(1-(now-hitTime)/.35,0,1) or 0
    local color=white:Lerp(red,pulse)
    if targetStyle == "ghosts" then
        if targetMarker then targetMarker.Visible = false end
        drawGhosts(camera,head,now,color)
        return
    end
    drawGhosts()
    if not targetMarker then createMarker() end
    local point,visible=camera:WorldToScreenPoint(head.Position-Vector3.new(0,1.3,0))
    targetMarker.Visible=visible
    if not visible then return end
    local scale=camera.ViewportSize.Y/(2*point.Z*math.tan(math.rad(camera.FieldOfView)/2))
    local size=math.clamp(2.4*scale,42,220)*(1+.045*math.sin(now*5)+pulse*.12)
    targetMarker.Position=px(point.X,point.Y)
    targetMarker.Size=px(size,size)
    targetMarker.Rotation=32+13*math.sin(now*2)
    for _,bar in ipairs(bars) do bar.BackgroundColor3=color end
end)
local displayedUserId
do
    local GuiService = game:GetService("GuiService")
    local arrows = {}
    local friendColor = rgb(85,255,140)
    local layer = make("Frame",gui,{
        Name="PlayerArrows", Size=UDim2.fromScale(1,1),
        BackgroundTransparency=1, Visible=false
    })

    Players.PlayerRemoving:Connect(function(player)
        if arrows[player] then
            arrows[player]:Destroy()
            arrows[player] = nil
        end
    end)

    Run:BindToRenderStep("VioletPlayerArrows",Enum.RenderPriority.Last.Value+4,function()
        local camera = workspace.CurrentCamera
        local character = me.Character
        local origin = character and character:FindFirstChild("HumanoidRootPart")
        layer.Visible = options.arrows == true and not main.Visible and camera ~= nil and origin ~= nil
        if not layer.Visible then return end

        local inset = GuiService:GetGuiInset()
        local center = camera.ViewportSize/2-inset
        local radius = math.clamp(camera.ViewportSize.Y*.11,42,100)
        for _,player in ipairs(Players:GetPlayers()) do
            if player == me then continue end
            local other = player.Character
            local root = other and other:FindFirstChild("HumanoidRootPart")
            local humanoid = other and other:FindFirstChildOfClass("Humanoid")
            local arrow = arrows[player]
            local eligible = root and humanoid and humanoid.Health > 0
                and (root.Position-origin.Position).Magnitude <= maxRange
            if not eligible then
                if arrow then arrow.Visible = false end
                continue
            end

            if not arrow then
                arrow = make("TextLabel",layer,{
                    AnchorPoint=Vector2.new(.5,.5), Size=px(26,26),
                    BackgroundTransparency=1, Text="▲", TextSize=22,
                    Font=Enum.Font.GothamBold, TextStrokeTransparency=.25, ZIndex=2
                })
                arrows[player] = arrow
            end
            local relative = camera.CFrame:PointToObjectSpace(root.Position)
            local direction = Vector2.new(relative.X,-relative.Y)
            if direction.Magnitude < .05 or (relative.Z > 0 and math.abs(relative.X) < relative.Z*.08) then
                direction = relative.Z > 0 and Vector2.new(0,1) or Vector2.new(0,-1)
            end
            local position = center + direction.Unit*radius
            arrow.Position = px(position.X,position.Y)
            arrow.Rotation = math.deg(math.atan2(direction.X,-direction.Y))
            arrow.TextColor3 = friends[player.UserId] and friendColor or white
            arrow.Visible = true
        end
    end)
end

Run:BindToRenderStep("VioletTargetHud",Enum.RenderPriority.Last.Value+2,function()
    local selected=main.Visible and me or locked
    local character=selected and selected.Character
    local humanoid=character and character:FindFirstChildOfClass("Humanoid")
    targetCard.Visible=options.targetHud and (main.Visible or (humanoid~=nil and humanoid.Health>0))
    if not targetCard.Visible or not selected then return end
    if displayedUserId~=selected.UserId then
        displayedUserId=selected.UserId
        portrait.Image="rbxthumb://type=AvatarHeadShot&id="..selected.UserId.."&w=150&h=150"
    end
    local max=humanoid and humanoid.MaxHealth or 100
    local hp=humanoid and humanoid.Health or (main.Visible and 100 or 0)
    local ratio=math.clamp(hp/math.max(max,1),0,1)
    targetName.Text=(main.Visible and translate("Пример · ") or "@")..selected.Name
    targetHealth.Text=string.format("%d / %d HP",math.ceil(hp),math.ceil(max))
    healthFill.Size=UDim2.new(ratio,0,1,0)
    healthFill.BackgroundColor3=red:Lerp(rgb(85,230,160),ratio)
end)
local oldMode,oldIcon
close.Modal=true
local function cursor()
    if main.Visible then
        if oldMode==nil then
            oldMode,oldIcon=Input.MouseBehavior,Input.MouseIconEnabled
        end
        Input.MouseBehavior=Enum.MouseBehavior.Default
        Input.MouseIconEnabled=true
        locked=nil
    elseif oldMode~=nil then
        Input.MouseBehavior=oldMode
        Input.MouseIconEnabled=oldIcon
        oldMode=nil
    end
end
main:GetPropertyChangedSignal("Visible"):Connect(cursor)
cursor()
Input.WindowFocusReleased:Connect(function() locked=nil end)
local mouseButtons={
    [Enum.UserInputType.MouseButton1]=true,
    [Enum.UserInputType.MouseButton2]=true,
    [Enum.UserInputType.MouseButton3]=true
}
local function aiming()
    local bind=binds.aimHold
    if not options.aim or not bind then return false end
    if mouseButtons[bind] then return Input:IsMouseButtonPressed(bind) end
    return Input:IsKeyDown(bind)
end
Run:BindToRenderStep("VioletAim",Enum.RenderPriority.Last.Value+1,function(dt)
    local mode=aimMode
    local camera=workspace.CurrentCamera
    local radius=camera and math.min(fovRadius,camera.ViewportSize.Y*.45) or fovRadius
    circle.Visible=camera~=nil and options.aim and mode=="FOV" and not main.Visible
    if circle.Visible then
        local inset=game:GetService("GuiService"):GetGuiInset()
        local midpoint=camera.ViewportSize/2-inset
        circle.Position=px(midpoint.X,midpoint.Y)
        circle.Size=px(radius*2,radius*2)
    end
    if main.Visible then cursor() return end
    if not aiming() or Input:GetFocusedTextBox() then locked=nil return end
    local cam,root=workspace.CurrentCamera,ready()
    if not cam or not root then locked=nil return end
    params.FilterDescendantsInstances={me.Character,cam}
    local pos=cam.CFrame.Position
    local eye=me.Character:FindFirstChild("Head") or root
    local function clear(head)
        if not head or (head.Position-root.Position).Magnitude>aimRange then return false end
        local delta=head.Position-pos
        if delta.Magnitude<.001 then return false end
        if options.aimThroughWalls then return true end
        if not visible(eye,head) then return false end
        local hit=workspace:Raycast(pos,delta,params)
        return not hit or hit.Instance:IsDescendantOf(head.Parent)
    end
    if mode~=lastMode then locked=nil lastMode=mode end
    local best=locked and locked.Parent==Players and target(locked)
    local center=cam.ViewportSize/2
    if best and mode=="FOV" then
        local point,onScreen=cam:WorldToViewportPoint(best.Position)
        if not onScreen or (Vector2.new(point.X,point.Y)-center).Magnitude>radius then best=nil end
    end
    if not clear(best) then
        locked,best=nil,nil
        local score=math.huge
        for _,p in ipairs(Players:GetPlayers()) do
            local head=target(p)
            if head then
                local point,onScreen=cam:WorldToViewportPoint(head.Position)
                local distance=(Vector2.new(point.X,point.Y)-center).Magnitude
                if onScreen and distance<score and (mode~="FOV" or distance<=radius) and clear(head) then
                    locked,best,score=p,head,distance
                end
            end
        end
    end
    if best then
        local desired=CFrame.lookAt(pos,best.Position)
        cam.CFrame=mode=="Normal" and cam.CFrame:Lerp(desired,1-math.exp(-15*dt)) or desired
    end
end)
switch(pages.Movement,0,"spider","Spider")
switch(pages.Movement,48,"doubleJump","Double Jump")
local speedBonus = 5.5
local speedButton = switch(pages.Movement,96,"speed","Speed Legit")
switch(pages.Movement,144,"sprint","Sprint",nil,nil,"[Shift]")
do
    local speedPopup = box("Frame",pages.Movement,0,192,380,51,nil,side)
    local toggleSpeedPopup=transitionPopup(speedPopup)
    local choices = {}
    local function drawSpeedChoices()
        for bonus,control in pairs(choices) do
            control.Text = string.format("+%.1f%s",bonus,bonus == speedBonus and "  ✓" or "")
            animate(control,{BackgroundColor3=bonus==speedBonus and purple or panel,
                TextColor3=bonus==speedBonus and side or white})
        end
    end
    for index,bonus in ipairs({2.5,5.5}) do
        choices[bonus] = button(speedPopup,15+(index-1)*180,6,170,"",function()
            speedBonus = bonus
            drawSpeedChoices()
        end)
        bindHint(choices[bonus],"speedChoice")
        localized[choices[bonus]] = nil
    end
    drawSpeedChoices()
    speedButton.MouseButton2Click:Connect(function()
        playGuiSound(toggleSpeedPopup() and "on" or "off")
    end)
end

do
    local settings = pages.Settings
    box("TextLabel",settings,0,0,380,35,"Цвет темы")
    local palette = {
        rgb(155,95,255), rgb(73,154,255), rgb(61,205,151),
        rgb(239,110,167), rgb(255,169,74)
    }
    local themeRings, languageButtons = {}, {}

    local function refreshSettings()
        for index,color in ipairs(palette) do
            animate(themeRings[index],{Transparency=purple==color and 0 or .8})
        end
        for code,control in pairs(languageButtons) do
            animate(control,{BackgroundColor3=code==language and purple or panel,
                TextColor3=code==language and side or white})
        end
    end

    for index,color in ipairs(palette) do
        local swatch = button(settings,49+(index-1)*59,44,42,"",function()
            purple = color
            for object,property in pairs(accentProperties) do object[property] = purple end
            selectTab(selectedTab)
            for _,draw in pairs(drawSwitches) do draw() end
            updateAimSettings()
            showFeatureHint(hoveredFeature)
            refreshSettings()
        end)
        bindHint(swatch,"theme")
        swatch.Size = px(42,42)
        swatch.BackgroundColor3 = color
        swatch.UICorner.CornerRadius = UDim.new(1,0)
        themeRings[index] = make("UIStroke",swatch,{
            Color=white, Thickness=2, ApplyStrokeMode=Enum.ApplyStrokeMode.Border
        })
    end

    box("TextLabel",settings,0,112,380,35,"Язык меню")
    for index,choice in ipairs({{"ru","🇷🇺 Русский"},{"en","🇬🇧 English"}}) do
        local code,label = choice[1],choice[2]
        languageButtons[code] = button(settings,23+(index-1)*174,155,160,label,function()
            language = code
            for object,entry in pairs(localized) do
                object[entry.property] = translate(entry.source)..(entry.suffix or "")
            end
            for _,draw in pairs(drawSwitches) do draw() end
            updateAimSettings()
            showFeatureHint(hoveredFeature)
            refreshSettings()
        end)
        bindHint(languageButtons[code],"language")
    end
    refreshSettings()
end

do
    local settings = pages.Settings
    local lighting = game:GetService("Lighting")
    local disabled = {}
    local originalShadows
    local lightingConnection, cameraConnection, cameraChanged

    local function reduceEffect(effect)
        if (effect:IsA("BloomEffect") or effect:IsA("SunRaysEffect")
            or effect:IsA("DepthOfFieldEffect")) and effect.Enabled then
            disabled[effect] = true
            effect.Enabled = false
        end
    end

    local function watchCamera()
        if cameraConnection then cameraConnection:Disconnect() end
        local camera = workspace.CurrentCamera
        if not camera then return end
        cameraConnection = camera.ChildAdded:Connect(reduceEffect)
        for _,effect in ipairs(camera:GetChildren()) do reduceEffect(effect) end
    end

    local function setOptimizations(enabled)
        if enabled then
            originalShadows = lighting.GlobalShadows
            lighting.GlobalShadows = false
            lightingConnection = lighting.ChildAdded:Connect(reduceEffect)
            for _,effect in ipairs(lighting:GetChildren()) do reduceEffect(effect) end
            cameraChanged = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
            watchCamera()
        else
            if lightingConnection then lightingConnection:Disconnect() lightingConnection = nil end
            if cameraConnection then cameraConnection:Disconnect() cameraConnection = nil end
            if cameraChanged then cameraChanged:Disconnect() cameraChanged = nil end
            if originalShadows ~= nil then
                lighting.GlobalShadows = originalShadows
                originalShadows = nil
            end
            for effect in pairs(disabled) do
                if effect.Parent then effect.Enabled = true end
            end
            table.clear(disabled)
        end
    end

    local function icon(parent,image)
        return make("ImageLabel",parent,{
            Image=image, Position=px(12,9), Size=px(20,20),
            BackgroundTransparency=1, ImageColor3=white
        })
    end
    local speakerPath = "rbxasset://textures/ui/VoiceChat/SpeakerNew/"
    local speaker
    local soundsButton = switch(settings,198,"sounds","Звуки меню",nil,function(enabled)
        if speaker then speaker.Image = speakerPath..(enabled and "Unmuted40.png" or "Muted.png") end
    end)
    speaker = icon(soundsButton,speakerPath.."Unmuted40.png")
    local optimizationButton = switch(settings,242,"optimizations","Optimizations",setOptimizations)
    icon(optimizationButton,"rbxasset://textures/ui/Gear.png")
    gui.Destroying:Connect(function() setOptimizations(false) end)
end

local movementInput
do
    local CLIMB_SPEED = 22
    local WALL_REACH = 3.5
    local DOUBLE_JUMP_SPEED = 50
    local spiderHeld
    local jumped, usedDoubleJump = false, false
    local humanoid, root, stateConnection
    local baseWalkSpeed, boostedWalkSpeed
    local debris = game:GetService("Debris")
    local wallRay = RaycastParams.new()
    wallRay.FilterType = Enum.RaycastFilterType.Exclude
    wallRay.RespectCanCollide = true

    local function jumpRing()
        local hit = workspace:Raycast(root.Position,Vector3.new(0,-8,0),wallRay)
        if not hit then return end
        local ring = Instance.new("Folder")
        ring.Name = "VioletJumpCircle"
        local normal = hit.Normal
        local tangent = normal:Cross(Vector3.xAxis).Unit
        if math.abs(normal.X) > .9 then tangent = normal:Cross(Vector3.zAxis).Unit end
        local bitangent = tangent:Cross(normal)
        local center = hit.Position+normal*.075
        local duration = .62
        local segments = 28
        for index=1,segments do
            local angle = index*2*math.pi/segments
            local radial = tangent*math.cos(angle)+bitangent*math.sin(angle)
            local function segmentPose(radius)
                local position = center+radial*radius
                return CFrame.lookAt(position,position+radial,normal)
            end
            local segment = make("Part",ring,{
                Anchored=true, CanCollide=false, CanTouch=false, CanQuery=false,
                CastShadow=false, Material=Enum.Material.Neon, Color=purple,
                Transparency=.12, Size=Vector3.new(.23,.05,.12), CFrame=segmentPose(.85)
            })
            tweens:Create(segment,TweenInfo.new(duration,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{
                CFrame=segmentPose(4.6), Size=Vector3.new(1.05,.05,.15), Transparency=1
            }):Play()
        end
        ring.Parent = workspace
        debris:AddItem(ring,duration+.08)
    end

    local function restoreWalkSpeed()
        if humanoid and boostedWalkSpeed and humanoid.WalkSpeed == boostedWalkSpeed then
            humanoid.WalkSpeed = baseWalkSpeed
        end
        baseWalkSpeed, boostedWalkSpeed = nil, nil
    end

    local function attachCharacter(character)
        local newHumanoid = character:WaitForChild("Humanoid")
        local newRoot = character:WaitForChild("HumanoidRootPart")
        if character ~= me.Character then return end
        if stateConnection then stateConnection:Disconnect() end
        restoreWalkSpeed()
        humanoid, root = newHumanoid, newRoot
        spiderHeld, jumped, usedDoubleJump = nil, false, false
        wallRay.FilterDescendantsInstances = {character}
        stateConnection = humanoid.StateChanged:Connect(function(_, state)
            if state == Enum.HumanoidStateType.Jumping then
                jumped = true
                if options.jumpCircle then jumpRing() end
            elseif state == Enum.HumanoidStateType.Landed
                or state == Enum.HumanoidStateType.Running
                or state == Enum.HumanoidStateType.Swimming
                or state == Enum.HumanoidStateType.Climbing
                or state == Enum.HumanoidStateType.Seated then
                jumped, usedDoubleJump = false, false
            end
        end)
    end
    me.CharacterAdded:Connect(attachCharacter)
    if me.Character then task.spawn(attachCharacter, me.Character) end

    local function canMove()
        return root and root.Parent == me.Character and humanoid.Health > 0 and not humanoid.Sit
    end

    movementInput = function(input)
        local code = mouseButtons[input.UserInputType] and input.UserInputType or input.KeyCode
        if options.spider and code == binds.spider then
            spiderHeld = input
            return true
        end
        if code == Enum.KeyCode.Space and options.doubleJump and canMove()
            and jumped and not usedDoubleJump and humanoid.FloorMaterial == Enum.Material.Air then
            usedDoubleJump = true
            local velocity = root.AssemblyLinearVelocity
            root.AssemblyLinearVelocity = Vector3.new(velocity.X, DOUBLE_JUMP_SPEED, velocity.Z)
            return true
        end
    end

    Input.InputEnded:Connect(function(input)
        if input == spiderHeld then spiderHeld = nil end
    end)
    Input.WindowFocusReleased:Connect(function()
        spiderHeld = nil
        nativeSprintHeld = false
        refreshHud()
    end)
    main:GetPropertyChangedSignal("Visible"):Connect(function()
        if main.Visible then spiderHeld = nil end
    end)
    Run.PreSimulation:Connect(function()
        local shiftHeld = options.sprint == true and not main.Visible
            and not Input:GetFocusedTextBox() and Input:IsKeyDown(Enum.KeyCode.LeftShift)
        if shiftHeld ~= nativeSprintHeld then
            nativeSprintHeld = shiftHeld
            refreshHud()
        end
        if options.speed and canMove() then
            if humanoid.WalkSpeed ~= boostedWalkSpeed then
                baseWalkSpeed = humanoid.WalkSpeed
            end
            boostedWalkSpeed = baseWalkSpeed > 0 and baseWalkSpeed+speedBonus or baseWalkSpeed
            if humanoid.WalkSpeed ~= boostedWalkSpeed then
                humanoid.WalkSpeed = boostedWalkSpeed
            end
        elseif boostedWalkSpeed then
            restoreWalkSpeed()
        end
        if not spiderHeld or not options.spider or main.Visible or not canMove() then return end
        local look = root.CFrame.LookVector
        local forward = Vector3.new(look.X, 0, look.Z)
        if forward.Magnitude < 0.01 then return end
        local hit = workspace:Raycast(root.Position, forward.Unit * WALL_REACH, wallRay)
        if not hit or math.abs(hit.Normal.Y) > 0.25 then return end
        local push = Vector3.new(-hit.Normal.X, 0, -hit.Normal.Z).Unit * 4
        root.AssemblyLinearVelocity = Vector3.new(push.X, CLIMB_SPEED, push.Z)
    end)
end

Input.InputBegan:Connect(function(i,processed)
    if i.KeyCode==Enum.KeyCode.RightShift or (i.KeyCode==Enum.KeyCode.Minus and not processed) then
        if not Input:GetFocusedTextBox() then
            binding=nil
            refreshHud()
            playGuiSound(main.Interactable and "off" or "on")
            toggle()
        end
        return
    end
    if binding then
        local code
        if i.UserInputType==Enum.UserInputType.Keyboard then
            code=i.KeyCode
        elseif (binding=="aimHold" or binding=="spider") and mouseButtons[i.UserInputType] then
            code=i.UserInputType
        else
            return
        end
        if code==Enum.KeyCode.Unknown or code==Enum.KeyCode.Minus then return end
        if code==Enum.KeyCode.Space then notify(translate("Пробел используется для прыжка"),true) return end
        if code==Enum.KeyCode.Escape or code==Enum.KeyCode.Backspace then
            binds[binding]=nil
        else
            for key,b in pairs(binds) do
                if b==code and key~=binding then notify(translate("Занято: ")..translate(names[key]),true) return end
            end
            binds[binding]=code
        end
        binding=nil
        refreshHud()
        return
    end
    if not processed and not Input:GetFocusedTextBox() then
        if not main.Visible and movementInput(i) then return end
        for key,b in pairs(binds) do
            if key~="spider" and actions[key] and b==i.KeyCode then actions[key]() return end
        end
    end
end)
