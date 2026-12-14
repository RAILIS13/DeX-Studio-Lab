def once(text, old, new):
    if text.count(old)!=1: raise ValueError("Missing or ambiguous anchor: "+repr(old[:100]))
    return text.replace(old,new,1)

def section(text,start,end,replacement):
    i=text.index(start); j=text.index(end,i+len(start)); return text[:i]+replacement+text[j:]
