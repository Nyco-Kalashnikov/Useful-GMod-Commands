

-- Useful GMod Commands
-- Smart PillBot
--
-- Installation:
-- Put this file in:
-- GarrysMod\garrysmod\lua\autorun
--
-- Run using:
-- lua_openscript autorun/smartpillbot.lua
--
-- Commands:
-- pillbot_behavior follow
-- pillbot_behavior aggressive
-- pillbot_behavior defensive
-- pillbot_behavior wander
-- pillbot_behavior stay
--
-- Change Pill Model:
-- pillbot_model zombie_poison
-- pillbot_model zombie_torso
--
-- Description:
-- A configurable PillBot companion for Garry's Mod.
-- Supports multiple behaviors and dynamic model switching.
--
-- Requires:
-- Parakeet's Pill Pack
--
-- Project:
-- Useful GMod Commands

--lua_run local C={pillID="zombie_poison",botName="PillBot",health=300,moveSpeed=400,followDistance=150,defensiveRange=500,aggressiveRange=2000} local _,f=debug.getupvalue(pk_pills._M.register,2) local p=f[C.pillID] if not p then print("[PillBot] Pill not found!") return end local owner for _,ply in ipairs(player.GetAll()) do if not ply:IsBot() then owner=ply break end end local bot=player.CreateNextBot(C.botName) if not IsValid(bot) then print("[PillBot] Bot creation failed!") return end bot:SetModel(p.model) bot:SetHealth(C.health) bot:Give("weapon_pistol") local behavior="follow" local validBehaviors={follow=true,stay=true,wander=true,defensive=true,aggressive=true} local function FindTarget(range) for _,ent in ipairs(ents.FindInSphere(bot:GetPos(),range)) do if ent:IsNPC() and ent:Health()>0 and ent~=owner and ent:Disposition(bot)==D_HT then return ent end end return nil end concommand.Add("pillbot_behavior",function(ply,cmd,args) local mode=string.lower(args[1] or "") if not validBehaviors[mode] then print("[PillBot] Available: follow, stay, wander, defensive, aggressive") return end behavior=mode print("[PillBot] Behavior changed to:",behavior) end) local wanderYaw=0 local nextWanderTurn=0 hook.Add("StartCommand","SmartPillBot_Control",function(ply,cmd) if ply~=bot or not IsValid(bot) then return end cmd:ClearMovement() if behavior=="follow" then if not IsValid(owner) then return end local d=owner:GetPos()-bot:GetPos() if d:Length()>C.followDistance then cmd:SetViewAngles(d:Angle()) cmd:SetForwardMove(C.moveSpeed) end end if behavior=="stay" then cmd:SetForwardMove(0) cmd:SetSideMove(0) end if behavior=="wander" then if CurTime()>nextWanderTurn then wanderYaw=math.random(-180,180) nextWanderTurn=CurTime()+3 end cmd:SetViewAngles(Angle(0,wanderYaw,0)) cmd:SetForwardMove(C.moveSpeed*0.5) end if behavior=="defensive" or behavior=="aggressive" then local range=C.defensiveRange if behavior=="aggressive" then range=C.aggressiveRange end local target=FindTarget(range) if IsValid(target) then local d=target:WorldSpaceCenter()-bot:GetShootPos() cmd:SetViewAngles(d:Angle()) bot:SelectWeapon("weapon_pistol") cmd:SetButtons(IN_ATTACK) if target:GetPos():Distance(bot:GetPos())>250 then cmd:SetForwardMove(C.moveSpeed) end end end end)


-- =========================
-- CONFIGURATION
-- =========================

local CONFIG = {
    pillID = "zombie_poison",
    botName = "PillBot",

    health = 300,
    moveSpeed = 400,

    followDistance = 150,
    defensiveRange = 500,
    aggressiveRange = 2000,
}

-- =========================
-- FIND PILL MODEL
-- =========================

local _, forms = debug.getupvalue(
    pk_pills._M.register,
    2
)

local pill = forms[CONFIG.pillID]

if not pill then
    print("[PillBot] Pill not found!")
    return
end

-- =========================
-- FIND OWNER
-- =========================

local owner

for _, ply in ipairs(player.GetAll()) do
    if not ply:IsBot() then
        owner = ply
        break
    end
end

-- =========================
-- CREATE BOT
-- =========================

local bot = player.CreateNextBot(CONFIG.botName)

if not IsValid(bot) then
    print("[PillBot] Bot creation failed!")
    return
end

bot:SetModel(pill.model)
bot:SetHealth(CONFIG.health)
bot:Give("weapon_pistol")

print("[PillBot] Created:", pill.model)

-- =========================
-- BEHAVIOR SETTINGS
-- =========================

local behavior = "follow"

local validBehaviors = {
    follow = true,
    stay = true,
    wander = true,
    defensive = true,
    aggressive = true,
}

-- =========================
-- TARGET FINDER
-- =========================

local function FindTarget(range)
    local targets = ents.FindInSphere(
        bot:GetPos(),
        range
    )

    for _, ent in ipairs(targets) do
        if ent:IsNPC()
            and ent:Health() > 0
            and ent ~= owner
        then
            if ent:Disposition(bot) == D_HT then
                return ent
            end
        end
    end

    return nil
end

-- =========================
-- BEHAVIOR COMMAND
-- =========================

concommand.Add("pillbot_behavior", function(ply, cmd, args)
    local mode = string.lower(args[1] or "")

    if not validBehaviors[mode] then
        print("[PillBot] Available modes:")
        print("follow, stay, wander, defensive, aggressive")
        return
    end

    behavior = mode

    print("[PillBot] Behavior changed to:", behavior)
end)


-- =========================
-- MODEL COMMAND
-- =========================

concommand.Add("pillbot_model", function(ply, cmd, args)
    local pillID = string.lower(args[1] or "")

    if pillID == "" then
        print("[PillBot] Usage: pillbot_model <pillID>")
        return
    end

    local pill = forms[pillID]

    if not pill then
        print("[PillBot] Pill not found:", pillID)
        return
    end

    if not pill.model then
        print("[PillBot] This pill has no model!")
        return
    end

    bot:SetModel(pill.model)

    print("[PillBot] Model changed to:", pill.model)
end)
-- =========================
-- BOT CONTROL
-- =========================

local wanderYaw = 0
local nextWanderTurn = 0

hook.Add("StartCommand", "SmartPillBot_Control", function(ply, cmd)
    if ply ~= bot then return end
    if not IsValid(bot) then return end

    cmd:ClearMovement()

    -- FOLLOW
    if behavior == "follow" then
        if not IsValid(owner) then return end

        local direction = owner:GetPos() - bot:GetPos()

        if direction:Length() > CONFIG.followDistance then
            cmd:SetViewAngles(direction:Angle())
            cmd:SetForwardMove(CONFIG.moveSpeed)
        end
    end

    -- STAY
    if behavior == "stay" then
        cmd:SetForwardMove(0)
        cmd:SetSideMove(0)
    end

    -- WANDER
    if behavior == "wander" then
        if CurTime() > nextWanderTurn then
            wanderYaw = math.random(-180, 180)
            nextWanderTurn = CurTime() + 3
        end

        cmd:SetViewAngles(Angle(0, wanderYaw, 0))
        cmd:SetForwardMove(CONFIG.moveSpeed * 0.5)
    end

    -- DEFENSIVE / AGGRESSIVE
    if behavior == "defensive"
        or behavior == "aggressive"
    then
        local range = CONFIG.defensiveRange

        if behavior == "aggressive" then
            range = CONFIG.aggressiveRange
        end

        local target = FindTarget(range)

        if IsValid(target) then
            local direction =
                target:WorldSpaceCenter() - bot:GetShootPos()

            cmd:SetViewAngles(direction:Angle())

            bot:SelectWeapon("weapon_pistol")

            cmd:SetButtons(IN_ATTACK)

            if target:GetPos():Distance(bot:GetPos()) > 250 then
                cmd:SetForwardMove(CONFIG.moveSpeed)
            end
        end
    end
end)



