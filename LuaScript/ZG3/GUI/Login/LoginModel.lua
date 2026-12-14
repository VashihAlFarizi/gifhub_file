local LoginModel = 
{
}

setmetatable(LoginModel, LoginModel)

LoginModel.__index = function(t, key)
	local var = rawget(LoginModel, key)
	return var
end

function LoginModel.New()
    local instance = {}
    setmetatable(instance, LoginModel)
    instance:Construct()
    return instance
end

function LoginModel:Construct()
    self.serverMap = {}
end

function LoginModel:AddServer(gameObject, loginServer)
    self.serverMap[gameObject] = loginServer
end

function LoginModel:GetServer(gameObject)
    return self.serverMap[gameObject]
end

function LoginModel:SelectServerByNode(gameObject)
    for k, v in pairs(self.serverMap) do
        local isSelected = k == gameObject
        v:Select(isSelected)
    end
end

function LoginModel:Clear()
    self.serverMap = {}
end

return LoginModel


