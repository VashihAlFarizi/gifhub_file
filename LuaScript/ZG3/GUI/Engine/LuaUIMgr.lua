local GuiUtils = ZG3.Utils.GuiUtils
local RaidConfig = LTConfig.RaidConfig
local Utils = require('ZG3/Utils/Utils')

local LuaUIMgr =
{
    uiRoot = nil,
    
    useMainCircleMenu = true, --是否使用测试用菜单样式

    --面板引用，记得OnDestroy时要把引用解了
    teamRootPanel = nil,
    teamMsgPanel = nil,
    teamMatchPanel = nil,
    teamCenterPanel = nil,
    commonAnnounceBottomMessage = nil,
    commonBombBox = nil,
    commonQueueMessage = nil,
    specialMsgAll = nil, 
    channelChatPanel = nil,
    miniMapView = nil, --小地图
    headViewPanel = nil, --头像
    raidTimePanel = nil, --副本时间
    arenaScorePanel = nil, --竞技场积分面板
    arenaWaitRevivePanel = nil, --竞技场重生面板
    allyHPBar = nil, --友方怪血条
    hangupReminder = nil, --挂机提醒
    quickMenuPanel = nil, --菜单面板
    battleCardPanel = nil, --战斗卡牌面板
    normalSkillChange = nil, --普攻切换面板
	hudPanel = nil, --hud面板
	dropPanel = nil, --掉落面板
    rollPanel = nil, --roll点面板
    playerAttrPanel = nil,
    cardGroupPanel = nil, --卡组界面
    bossViewPanel = nil,
    worldHudPanel = nil,    --世界hud
    raidHudPanel = nil,     --副本里的hud
    noviceCollectionPanel = nil,    --主ui guide提示
    gatherHudPanle = nil,   -- 采集物hud
    pvpNoticePanel = nil,

    HERO_PANEL_MODEL_TABLE = {}, --面板角色武器模型，不用每次都去加载(lua table 长度从1开始), 1:角色,2:武器,3:背包,4:摩托车
}
local M = LuaUIMgr
local this = M

function M.CallLuaUIFunction(panelName, funcName, ...)
    local panel = this[panelName]
    if panel ~= nil then
        return this[panelName][funcName](...)
    end
end

-- 清除血瓶和绝技的客户端cd
function M.ClearAllCds()
    for i=1,this.battleCardPanel.UNIQUE_SLOT_NUM do
        this.battleCardPanel.ucardCooldowns[i] = 0
    end
end

return LuaUIMgr