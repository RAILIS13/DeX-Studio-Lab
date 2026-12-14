local L=require('../src/Integration/Interface/Language')
assert(L.next('EN')=='PT' and L.next('PT')=='ES' and L.next('ES')=='EN')
assert(L.translate('PT','Properties')=='Propriedades')
assert(L.translate('ES','Close')=='Cerrar')
assert(L.translate('EN','Notepad')=='Notepad')
assert(L.translate('PT','Unknown control')=='Unknown control')
print('PASS 5 language checks')
assert(L.displayName('PT','Workspace',true)=='Workspace')
assert(L.displayName('ES','ReplicatedStorage',true)=='ReplicatedStorage')
assert(L.displayName('PT','TextButton',false)=='texto botão')
assert(L.displayName('ES','LeftArm',false)=='izquierda brazo')
assert(L.displayName('PT','UnknownProjectName',false)=='UnknownProjectName')
assert(L.displayName('EN','TextButton',false)=='TextButton')
assert(L.displayName('PT','Part123',false)=='peça 123')
assert(L.translate('PT','Copy parts')=='Copiar partes')
assert(L.translate('ES','Search properties')=='Buscar propiedades')
local catalog=require('../src/Integration/Interface/LanguageCatalog')
local words=require('../src/Integration/Interface/ObjectVocabulary')
local count=0
for key,entry in pairs(catalog) do
    assert(L.translate('EN',key)==key)
    assert(L.translate('PT',key)==entry.PT and L.translate('ES',key)==entry.ES)
    count+=1
end
for key,entry in pairs(words) do
    assert(L.displayName('PT',key,false)==entry.PT)
    assert(L.displayName('ES',key,false)==entry.ES)
    assert(L.displayName('PT',key,true)==key)
    count+=1
end
print('PASS 9 added scenarios and '..count..' catalog entries')
