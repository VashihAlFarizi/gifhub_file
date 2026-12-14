local DisplayMessageId = {
----公共消息------------------------------------------------
    QUEUE = 1,                  --正下方堆叠（最多同时显示三条）
    CHAT_SYSTEM = 2,            --聊天-系统频道
    CHAT_BATTLE = 3,            --聊天-战斗频道
    IM_SYSTEM = 4,              --系统IM
    ANNOUNCEMENT_BOTTOM = 5,    --底部公告
    DEBUG = 6,                  --调试信息，不显示
    SELECT = 7,                 --两个按钮的模态确认窗口
    CONFIRM = 8,                --一个按钮的模态确认窗口
    CHAT_MONITOR = 9,           --聊天-监控频道
    CHAT_TEAM = 10,             --聊天-组队频道
    CHAT_UNION = 11,            --聊天-帮会频道
    CHAT_WORLD = 12,            --聊天-世界频道
    NOTIFY_TOP = 101,           --系统通知-顶部
    NOTIFY_LOCKSCREEN = 102,    --系统通知-锁屏
    
----特殊消息------------------------------------------------
    PVP_KILL = 300,             --pvp关宁校场击杀消息
    PVP_ASSIST = 301,           --pvp关宁校场助攻消息
    PVP_COKILL = 302,           --pvp关宁校场协杀消息
}

return DisplayMessageId