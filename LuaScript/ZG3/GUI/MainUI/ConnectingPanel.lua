local UIUtils = require("ZG3/Utils/UIUtils")
local LuaDataMgr = require("ZG3/Manager/LuaDataManager")
local PanelManager = require("ZG3/GUI/Engine/PanelManager")
local PanelMsgManager = require("ZG3/GUI/Engine/PanelMsgManager")
local EventConstants = require("ZG3/Constants/EventConstants")
local PanelId = require("ZG3/GUI/Engine/PanelId")
local MessageManager = require("ZG3/Manager/MessageManager")
local UnityTime = UnityEngine.Time
local UnityRect = UnityEngine.Rect
local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")

local ConnectingPanel = {

}
local M = ConnectingPanel
local this = ConnectingPanel
function M.Awake(go)
	--获取UITexture组件
	this.ConnectingTex = UIUtils.FindChildComponent(go, "ConnectingTex", UITexture)		 
    local luaComp = go:GetComponent(typeof(ZG3.Lua.LuaComponent))
    --注册显示/隐藏界面的消息
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.SHOW_WAITING_PANEL, this.OnShowConnectingPanel)
    PanelMsgManager.RegisterHandler(luaComp, EventConstants.HIDE_WAITING_PANEL, this.OnHideConnectingPanel)      
    --初始化行数 / 列数
	this.ROW_NUM = 2
	this.COLUMN_NUM = 3
	--初始化偏移量及计数器
	this.offset_x = 0
	this.offset_y = 1 / this.ROW_NUM
	this.timeCount = 0
	--一套动作完成的时间
	this.TOTAL_TIME = 1
end

function M.Update()
	--修改UV Rect 使图片动起来
	this.timeCount = this.timeCount + UnityTime.deltaTime
    if this.timeCount > this.TOTAL_TIME / (this.ROW_NUM * this.COLUMN_NUM) then
    	this.timeCount = 0
        this.offset_x = this.offset_x + 1 / this.COLUMN_NUM
        if this.offset_x > 1 then
            this.offset_x = 1 / this.COLUMN_NUM
            this.offset_y = this.offset_y + 1 / this.ROW_NUM
            if this.offset_y > 1 then
                this.offset_y = 0
            end
        end     

        this.ConnectingTex.uvRect = UnityRect.New(this.offset_x, this.offset_y, 1 / this.COLUMN_NUM, 1 / this.ROW_NUM)
        this.ConnectingTex.uvChanged = true
   end  
end

function M.OnShowConnectingPanel()
	--显示连接界面
	PanelManager.CheckShow(PanelId.CONNECTING)
end
function M.OnHideConnectingPanel()
	--隐藏连接界面
	PanelManager.Close(PanelId.CONNECTING)
end
return ConnectingPanel