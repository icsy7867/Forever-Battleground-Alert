-- Shared offline utilities. All layers use uncompressed bottom-origin BGRA.
local D={}
function D.byte(n) return math.max(0,math.min(255,math.floor(n))) end
function D.open(dir,name,size)
    local f=assert(io.open(dir..name..".tga","wb"))
    local lo,hi=size%256,math.floor(size/256)
    f:write(string.char(0,0,2,0,0,0,0,0,0,0,0,0,lo,hi,lo,hi,32,8))
    return f
end
function D.sector(angle,count,offset,radius)
    return ((angle*count/(2*math.pi)-offset)%1-.5)*2*math.pi*radius/count
end
return D
