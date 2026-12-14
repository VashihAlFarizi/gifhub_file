local GuiUtils = ZG3.Utils.GuiUtils

local M =
{
	
}

ProtectFlashMessage = M;
local this = M;

function M.Awake(go)
	this.gameObject = go;
	this.label = go.transform:Find("RootView/Message"):GetComponent(typeof(UILabel));
	this.rootGo = go.transform:Find("RootView");
    
    this.rootGo2 = go.transform:Find("RootView2")
    this.label2 = go.transform:Find("RootView2/Message1"):GetComponent(typeof(UILabel));
    this.label3 = go.transform:Find("RootView2/Message2"):GetComponent(typeof(UILabel));
	this.label4 = go.transform:Find("RootView2/Message3"):GetComponent(typeof(UILabel));
end

function M.OnDestroy()
    ProtectFlashMessage = nil
end

function M.ShowMsg(message, type)
	if type == 2 then
		this.rootGo.gameObject:SetActive(true);
		this.label.text = message;
		this.rootGo2.gameObject:SetActive(false);
		GuiUtils.PlayTweensForward(this.rootGo.gameObject, true);
    elseif type == 3 then
		this.rootGo.gameObject:SetActive(false);
		this.rootGo2.gameObject:SetActive(true);
		local index = string.find(message, "$", 1, true)
		local index2 = string.find(message, "$", index + 1, true)
		this.label2.text = string.sub(message, 1, index - 1);
		this.label3.text = string.sub(message, index + 1, index2 - 1);
		this.label4.text = string.sub(message, index2 + 1, -1);
		GuiUtils.PlayTweensForward(this.rootGo2.gameObject, true);
	end
end

function M.OnShow(msg)
	M.ShowMsg(msg.data[0], msg.data[1])
end

return ProtectFlashMessage
