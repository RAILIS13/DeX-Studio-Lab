-- Label and display-name localization; never mutates actual Instance.Name or API keys.
local LanguageCatalog=LanguageCatalog or require("./LanguageCatalog")
local ObjectVocabulary=ObjectVocabulary or require("./ObjectVocabulary")
local Language={}
function Language.translate(lang,key)
    local entry=LanguageCatalog[key]
    return (entry and entry[lang]) or key
end
function Language.has(key) return LanguageCatalog[key]~=nil end
function Language.next(lang) return lang=='EN' and 'PT' or lang=='PT' and 'ES' or 'EN' end
function Language.displayName(lang,name,preserve)
    if preserve or lang=='EN' or type(name)~='string' then return name end
    if #name>120 or name:find('[^%w_ %-]') then return name end
    local separated=name:gsub('(%u)(%u%l)','%1 %2'):gsub('(%l)(%u)','%1 %2'):gsub('(%a)(%d)','%1 %2'):gsub('[_%-]',' ')
    local words,changed={},false
    for word in separated:gmatch('%S+') do
        local entry=ObjectVocabulary[word:lower()]
        if entry and entry[lang] then
            words[#words+1]=entry[lang]; changed=true
        elseif word:match('^%d+$') then words[#words+1]=word
        else return name end -- preserve proper names and unknown identifiers
    end
    return changed and table.concat(words,' ') or name
end
return Language
