local UnityClassUtils = require("ZG3/Utils/UnityClassUtils")

local M = 
{
    DETECTING_MSG = "正在检测补丁...",
    DOWNLOAD_MSG = "正在下载补丁 %d/%d",
    APPLY_MSG = "正在解压补丁 %d/%d",
    DELTA = 0.01
}
local this = M

function M.Awake(go)
    this.gameObject = go
    this.msgLabel = go.transform:Find("MsgLabel"):GetComponent(typeof(UILabel))
    this.progressSprite = go.transform:Find("ProgressSprite"):GetComponent(typeof(UISprite))
end

function M.OnShow(msg)
    this.gameObject:SetActive(true)
    this.msgLabel.text = this.DETECTING_MSG
    this.progressSprite.gameObject:SetActive(false)
    this.patchCount = 0
end

function M.OnBeginDownload(patchCount)
    if patchCount == 0 then
        UnityClassUtils.LogUtils.Debug("patch count is 0, nothing to download")
        return
    end
    
    this.patchCount = patchCount
    this.progress = 0;
    this.finishedCount = 0
    
    this.progressSprite.fillAmount = this.progress
    this.progressSprite.gameObject:SetActive(true)
    
    this.msgLabel.text = string.format(this.DOWNLOAD_MSG, this.finishedCount, this.patchCount)
end

function M.OnDownloadFinished()
    this.finishedCount = math.min(this.finishedCount + 1, this.patchCount)
    
    this.msgLabel.text = string.format(this.DOWNLOAD_MSG, this.finishedCount, this.patchCount)
    this.progress = this.finishedCount / this.patchCount
    this.progressSprite.fillAmount = this.progress
end

function M.OnBeginApply()
    if this.patchCount == 0 then
        UnityClassUtils.LogUtils.Debug("patch count is 0, nothing to apply")
        return
    end
    
    this.progress = 0;
    this.finishedCount = 0
    
    this.progressSprite.fillAmount = this.progress
    
    this.msgLabel.text = string.format(this.APPLY_MSG, this.finishedCount, this.patchCount)
end

function M.OnApplyFinished()
    this.finishedCount = math.min(this.finishedCount + 1, this.patchCount)
    
    this.msgLabel.text = string.format(this.APPLY_MSG, this.finishedCount, this.patchCount)
    this.progress = this.finishedCount / this.patchCount
    this.progressSprite.fillAmount = this.progress
end

function M.Update()
    if this.patchCount == 0 then
        return
    end
    
    local progressLimit = (this.finishedCount + 1) / this.patchCount - this.DELTA
    this.progress = math.max(this.progress, math.min(this.progress + this.DELTA, progressLimit))
    this.progressSprite.fillAmount = this.progress
end

return this
