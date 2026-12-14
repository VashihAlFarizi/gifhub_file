local PanelId = 
{
    FPS_DISPLAY = 1,
    GM = 2,
    BUBBLE_MSG = 3,
    HUD = 8,
    LOADING = 9,
    DIALOG = 10,
    SKILL_AREA = 11,
    CASTING_BAR = 17,
    TOUCH_CAST = 23,
    CLICK_HINT = 24,
    WAITING_MSG = 27,
    HURT_EFFECT = 35,
    STATE_MSG = 36,
    DIR_JOYSTICK = 45,
    ANNOUCEMENT = 65,
    ALLY_HP = 68, -- 友方怪血条
    BLACK_COVER = 80,
    MINI_MAP_VIEW = 86, --小地图
    DELEVELOP_SETTING = 87,
    SPECIAL_MSG_ALL = 88,
    PLAYER_EXP = 89, --玩家经验显示
    PATCH_INFO = 90, -- 补丁进度信息
    TEMP_COMMON_MESSAGE = 91,
    GDPR_PANEL = 92,

    REVIEW_LOGIN = 99,  --审核登陆dlg
    --ZG3 UI 从100开始
    PLAYER_INFO = 100,  --玩家信息
    HP_ENEMY = 101, --敌人血量
    MINI_MAP_AND_BUILD = 102,   --小地图和城建按钮(+设置)
    JOYSTICK = 103, --(摇杆 c#)
    HP_MY = 104,    --自己的血条信息
    MAINUI_BUTTONS = 105, --主ui按钮
    WORLD_ENERGY = 106, --世界左上角体力
    WORLD_DIAMOND = 143,
    WORLD_MAINUI_BUTTONS = 107, --世界主ui操作
    BUILDING_LIST = 108,    --建筑列表
    BUILDING_MENU = 109,    --建建筑菜单
    HERO_EQUIPMENT = 110, --英雄装备选择界面
    BAG = 111,  --背包
    BLUEPRINT=112,--蓝图界面
    WORKBENCH = 113,  --工作台
    SPLITDIALOG = 114,  --通用的拆分物品数量Dialog
    BOX = 115,      --仓库
    DEAD = 116,     --死亡
    TIPS = 117,     --
    CONNECTING = 118, --重新连接

    MYHOME = 120,   --回家dlg
    GATHER_PROGRESS = 121,  --采集进度

    WorldHUD = 122, --世界点上的ui
    FIELD_RESOURCE = 123,   --和120对应的喽
    CHANGE_NAME = 124,      --改名的Panel喽
    BUY_VITALITY = 125,     --买体力

    SWITCHLOADING = 126,     --策划嫌弃Login的loading喽
    MESSAGE = 127, --实际上是个Dialog
    UPDATE_MESSAGE = 146,--更新说明
    RESET_POINT = 128,
    FURNITURE_UPDATE_OVERVIEW = 129, --暂时只有一个通讯器
    FURNITURE_UPDATE_ADD = 130, 
    CHAT_MAIN = 131,        --主要聊天框
    SHOP_MAIN = 132,        --主要商店
    SHOP_OPEN_BOX = 145,    --商店开包
    SHOP_MORE = 156,        --商店展示
    CHAT_MESSAGE = 133,     --聊天提示框喽，就是带图片的弹窗
    FIRSTDEAD_MESSAGE = 134,
    SYSTEMSETTING = 135,--游戏设置

    RaidHUD = 136, --副本的ui,HUD目前只有unit可以用,采集物也需要，所以单搞一个

    GUIDE_MAIN_UI = 137,    --简单版任务引导?
    TUTORIAL_MAIN = 138,    --新手引导

    CHANGE_PET_NAME = 139,  --宠物改名
    PET_HOUSE = 140,  --宠物小屋

    GATHER_HUD = 141,   -- 采集物HUD
    PVP_RAID_TIP = 142,

    --143已占用

    PVP_NOTICE = 144,
    --145已占用
    --146已占用

    SHOWER_PROMPT_PANEL = 150,  --洗澡确认

    SEVEN_DAY_PANEL = 151,  -- 7日连登
    NOVICE_GIFT_PANEL = 152,  -- 新手礼包

    NOVICE_OPERATION_PANEL = 153,   --基本操作引导

    MESSAGE_ZOMBIE_PANEL = 154, --僵尸来袭提示

    MOTOR_BAG_PANEL = 155,  --摩托车背包界面
    --156已占用
    SHARE_PANEL = 157, --分享
    INSTAGRAM_PANEL = 158, --截屏

    PET_EXPEDITION_PANEL = 160, --宠物出征界面
    CHAT_ON_PANEL = 161,--聊天解鎖
    EXCHANGE_SHOP_PANEL = 162, --兌換商店

    PUSH_GIFT_PANEL = 163, --推送禮包

    SHOP_PROP_PANEL = 164, --商店抽獎概率
    
    BLUE_PRINT_TIPS_PANEL = 165,    --采集跳转蓝图提示页面

    LEVEL_UP_PANEL = 166,   --升级提醒页面

    MANDATORY_PANEL = 167,  --提示教学手册提示
	NPC_CHATDIALOG = 168,   --npc对话框的页面

    PET_DEBRIS_NEED_PANEL = 169,    --宠物领养成功/获取宠物玩具成功界面
    LENS_PANEL = 170,   --片头
	NPC_TASKPANEL = 171,   --npc对话框的页面

    PICK_BODY_COUNT_DOWN_PANEL = 172,
    CORPSE_PANEL = 173,

    UNION_ESTABLISH_PANEL = 174,    --公会申请创建面板
    UNION_INFOMATION_PANEL = 175,   --公会信息面板
}

return PanelId