local json = require("cjson/json")
local GameObject = UnityEngine.GameObject
local LogUtils = LTClient.Utils.LogUtils
local LuaComponent = ZG3.Lua.LuaComponent
local LuaUtils = ZG3.Utils.LuaUtils
local RoomMgr = ZG3.Share.RoomMgr.Instance
local EnvEffect = ZG3.Share.EnvEffect
local Animation = UnityEngine.Animation

EnvEffectEvent = {

}

local this = EnvEffectEvent

function EnvEffectEvent.DoTrigger(sceneEvent, pid, fromClient)
	if not sceneEvent.enable then
		return
	end
	if nil == this.effect then
		LogUtils.Warn ("EnvEffectEvent配置不正确，请指定EnvEffect！！")
		return
	end
	if not this.table.AlreadyTrigger and this.table.delayTime > 0 then
		sceneEvent:Invoke("PlayEffect", this.table.delayTime)
	else
		this.PlayEffect(sceneEvent)
	end
	sceneEvent.enable = false
end

function EnvEffectEvent.Awake(sceneEvent)
	LogUtils.Debug("EnvEffectEvent Awake")
	this.table = json.decode(sceneEvent.luaData, 1).EnvEffectEvent
	this.effect = GameObject.Find(this.table.effect):GetComponent(typeof(EnvEffect))
	if nil ~= this.effect then
		this.effect.gameObject:SetActive(this.effect.isEnableOnInit)
	end
end

function EnvEffectEvent.PlayEffect(sceneEvent)
	if nil == this.effect then
		LogUtils.Error("Effect为空，请检查EventID:", sceneEvent.eventId)
		return
	end

	this.effect.gameObject:SetActive(true)
	if this.effect.effectId ~= 0 then
		if this.effect.effectDelayTime > 0 then
			sceneEvent:Invoke("ExtraEffect", this.effect.effectDelayTime)
		else
			this.ExtraEffect(sceneEvent)
		end
	end

	if this.effect.animationPoint then
		if nil ~= this.table.stopAnimation and false ~= this.table.stopAnimation then
			local aniInChildren = this.effect.animationPoint:GetComponentsInChildren(typeof(Animation))
			for i = 1, aniInChildren.Length do
				local aniInChild = aniInChildren[i - 1]
				if nil ~= aniInChild.clip then
					aniInChild:get_Item(aniInChild.clip.name).speed = 0
				end
			end
		else
			if "" == this.table.aniClip then
				local aniInChildren = this.effect.animationPoint:GetComponentsInChildren(typeof(Animation))
				for i = 1, aniInChildren.Length do
					local aniInChild = aniInChildren[i - 1]
					this.ResetAnimation(sceneEvent, aniInChild)
					if sceneEvent.AlreadyTrigger and nil ~= aniInChild.clip then
						aniInChild:get_Item(aniInChild.clip.name).time = aniInChild.clip.length
					end
				end
			else
				local ani = this.effect.animationPoint:GetComponent(typeof(Animation))
				if nil ~= ani then
					this.ResetAnimation(sceneEvent, ani)
					if nil ~= ani:GetClip(this.table.aniClip) then
						ani:Stop(this.table.aniClip)
						ani:Play(this.table.aniClip)
						if sceneEvent.AlreadyTrigger then
							ani:get_Item(this.table.aniClip).time = ani:get_Item(this.table.aniClip).clip.length
						end
					else
	                    LogUtils.Warn("animationClip not found", ani.gameObject.name, this.table.aniClip);
					end
				end
			end
		end
	else
		if nil ~= this.table.stopAnimation and false ~= this.table.stopAnimation then
			local aniInChildren = this.effect:GetComponentsInChildren(typeof(Animation))
			for i = 1, aniInChildren.Length do
				local aniInChild = aniInChildren[i - 1]
				if nil ~= aniInChild.clip then
					aniInChild:get_Item(aniInChild.clip.name).speed = 0
				end
			end
		else
			if "" == this.table.aniClip then
				local aniInChildren = this.effect:GetComponentsInChildren(typeof(Animation))
				for i = 1, aniInChildren.Length do
					local aniInChild = aniInChildren[i - 1]
					this.ResetAnimation(sceneEvent, aniInChild)
					if sceneEvent.AlreadyTrigger and nil ~= aniInChild.clip then
						aniInChild:get_Item(aniInChild.clip.name).time = aniInChild.clip.length
					end
				end
			else
				local ani = this.effect:GetComponent(typeof(Animation))
				if nil ~= ani then
					this.ResetAnimation(sceneEvent, ani)
					if nil ~= ani:GetClip(this.table.aniClip) then
						ani:Stop(this.table.aniClip)
						ani:Play(this.table.aniClip)
						if sceneEvent.AlreadyTrigger then
							ani:get_Item(this.table.aniClip).time = ani:get_Item(this.table.aniClip).clip.length
						end
					else
	                    LogUtils.Warn("animationClip not found", ani.gameObject.name, this.table.aniClip);
					end
				end
			end
		end
	end
	RoomMgr.uxtool:ClearOrPlayParticle(this.effect.gameObject, true)
end

function EnvEffectEvent.ResetAnimation(sceneEvent, ani)
	ani.enabled = false;
	ani.enabled = true;
	this.effect.gameObject:SetActive(false)
	this.effect.gameObject:SetActive(true)
end

function EnvEffectEvent.ExtraEffect(sceneEvent)
	RoomMgr.uxtool:PlayEffect(this.effect)
end

function EnvEffectEvent.OnDrawGizmos(sceneEvent)

end

return EnvEffectEvent

