-- local clientToGameDelegate = require("ZG3/Service/AutoGen/ClientToGameDelegate")
-- local ServerMessageErrorId = UX.Constant.ServerMessageErrorId
local MessageManager = require("ZG3/Manager/MessageManager")
local EventConstants = require("ZG3/Constants/EventConstants")

local M = 
{}
local this = M

-- TODO: fix args
local function EnterHomeCallback(err, r0)
    -- print("-------------->EnterHomeCallback")
    -- if err ~= ServerMessageErrorId.Ok then
    --     print(("ERROR: failed to enter home, error code = %d"):format(err))
    --     MessageManager.SendMessage(EventConstants.HIDE_WAITING_PANEL, nil)
    --     return
    -- end
    this.homeData = r0
    -- print(("enter home, communityId = %d, homelandAddress = %d, id = %d")
        .format(tostring(this.homeData.CommunityId), this.homeData.HomelandAddress, tostring(this.homeData.Id)))
end

function M.RequestEnterHome(communityId, groupIndex, homelandId)
    if homelandId == 0 then
        -- print(("RequestEnterHomelandByAddress, communityId = %s, homelandAddress = %d"):format(tostring(communityId), groupIndex))
        -- clientToGameDelegate:RequestEnterHomelandByAddress(communityId, groupIndex).Callback = EnterHomeCallback
    else
        -- print(("RequestEnterHomeland, id = %d"):format(tostring(homelandId)))
        -- clientToGameDelegate:RequestEnterHomeland(homelandId).Callback = EnterHomeCallback
    end
end

return M

