local function layout(row)
    local range = row.AtlasLootRecipeRange
    if not range:IsShown() then return end

    local lockWidth = row.LockedIcon:IsShown() and row.LockedIcon:GetWidth() or 0
    local countWidth = row.Count:IsShown() and row.Count:GetStringWidth() or 0
    range:SetPoint("RIGHT", row, "RIGHT", -lockWidth - 3, 0)

    -- Blizzard anchors the name after SkillUps and the craftable count after the name.
    local available = row:GetWidth() - row.SkillUps:GetWidth() - lockWidth
        - countWidth - range:GetStringWidth() - 12
    row.Label:SetWidth(math.max(1, math.min(available, row.Label:GetUnboundedStringWidth())))
end

local function showRange(row, node)
    local info = node:GetData().recipeInfo
    if not info then return end
    info = Professions.GetHighestLearnedRecipe(info) or info
    local text = info.relativeDifficulty ~= Enum.TradeskillRelativeDifficulty.Trivial
        and AtlasLoot.Data.Profession.GetColorSkillRank(info.recipeID)
    local range = row.AtlasLootRecipeRange
    if not text or text == "" then
        if range then range:Hide() end
        return
    end

    if not range then
        range = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.AtlasLootRecipeRange = range
        hooksecurefunc(row, "SetCraftableCount", layout)
        row:HookScript("OnSizeChanged", layout)
    end
    range:SetText(text)
    range:Show()
    layout(row)
end

EventUtil.ContinueOnAddOnLoaded("Blizzard_Professions", function()
    -- AtlasLoot applies its Forever skill corrections when the crafting module loads.
    if not C_AddOns.LoadAddOn("AtlasLootClassic_Crafting") then return end
    local scrollBox = ProfessionsFrame.CraftingPage.RecipeList.ScrollBox
    scrollBox:ForEachFrame(showRange)
    scrollBox:RegisterCallback(ScrollBoxListMixin.Event.OnInitializedFrame,
        function(_, row, node) showRange(row, node) end, scrollBox)
end)
