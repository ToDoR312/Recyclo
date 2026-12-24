"""Rend les objets en 256x256, centrés, avec leur ombre portée (sans contour)."""
import sys; sys.path.insert(0,'.')
from kit import *; import items, cv2, numpy as np
out=sys.argv[1]; os.makedirs(out,exist_ok=True); only=sys.argv[2:]
reset(); studio(64)
for n,f in items.ITEMS.items():
    if only and n not in only: continue
    clear(); f(); p=f"{out}/{n}.png"
    big=np.array(shot(p,1.6,1.6,0,.17,ppc=224.56)); N=big.shape[0]
    solid=big[...,3]>205                     # l'ombre ne compte pas pour le centrage
    ys,xs=np.where(solid); dx=128-(xs.min()+xs.max())/2; dy=128-(ys.min()+ys.max())/2
    # couleurs prémultipliées pendant le déplacement : pas de liseré sombre
    al=big[...,3:].astype(np.float32)/255; col=big[...,:3]*al
    # ombre adoucie, qui s'efface avant le bord de l'image
    core=cv2.GaussianBlur(cv2.dilate(solid.astype(np.uint8),np.ones((3,3),np.uint8)).astype(np.float32),(3,3),0)[...,None]
    k=core+(1-core)*.5; pm=np.dstack([col*k,al*255*k]).astype(np.float32)
    pm=cv2.warpAffine(pm,np.float32([[1,0,dx],[0,1,dy]]),(256,256)); core=cv2.warpAffine(core,np.float32([[1,0,dx],[0,1,dy]]),(256,256))[...,None]
    g=np.clip(np.minimum(np.arange(256),255-np.arange(256))/26.,0,1); edge=(g[:,None]*g[None,:])[...,None]
    pm*=core+(1-core)*edge; a=np.maximum(pm[...,3:],1)/255
    Image.fromarray(np.dstack([np.clip(pm[...,:3]/a,0,255),pm[...,3]]).astype(np.uint8)).save(p)
