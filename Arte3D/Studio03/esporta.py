"""Esporta dal .blend in metri Y-up, per il rig interattivo di Frontiera."""
import bpy, math, tempfile, shutil
from pathlib import Path
from pxr import Usd, UsdGeom, UsdShade, UsdUtils, Sdf, Gf, Vt
import numpy as np
from collections import defaultdict
root=Path(__file__).resolve().parent
scene=bpy.context.scene
scene.frame_set(1)
bpy.context.view_layer.update()
dg=bpy.context.evaluated_depsgraph_get()
groups=defaultdict(list)
for obj in scene.objects:
 if obj.parent_type!='BONE':continue
 name=obj.name.split('.')[0]
 key=obj.parent_bone
 side='L' if '-' in key else 'R'
 group={'head':'Face','torso':'Body','arm':'Arm','fore':'Fore','leg':'Shin'}[key.rstrip('-1')]
 if group in ['Arm','Fore','Shin']:group+=side
 if name=='Coscia':group='Thigh'+side
 if name in ['Tesa','Corona','Nastro']:group='Hat'
 if name in ['Cinturone','Fibbia']:group='Belt'
 if name in ['Cappotto','Bordo','Revers','Spallone','Frangia schiena']:group='Coat'
 if name in ['Tracolla','Passante']:group='Strap'
 if name in ['Nodo','Foulard']:group='Scarf'
 if name in ['Lembo','Cucitura']:continue
 if name in ['Stivale','Suola']:group='Boot'+side
 if name in ['Palmo','Dito','Pollice']:group='Hand'+side
 if name in ['Occhio','Iride','Pupilla','Luce']:group='Eyes'
 if name in ['Capelli','Onde','Ciuffo','Nuca','Sopracciglio','Barba']:group='Hair'
 if name=='Frangia spalla':group='Fringe'+side
 if name=='Bacino':group='Pelvis'
 ev=obj.evaluated_get(dg);mesh=ev.to_mesh()
 if not mesh:continue
 mesh.transform(ev.matrix_world);mesh.calc_loop_triangles()
 verts=np.array([v.co[:] for v in mesh.vertices],np.float32)[:,[0,2,1]]
 normals=np.array([v.normal[:] for v in mesh.vertices],np.float32)[:,[0,2,1]]
 verts[:,2]*=-1;normals[:,2]*=-1
 # Raddrizza le braccia nella posa di riposo del rig. La rotazione viene applicata nel gioco.
 if group.startswith(('Fore','Arm','Hand','Fringe')):
  sign=-1 if side=='L' else 1
  verts[:,0]-=sign*np.clip((1.4-verts[:,1])*.24,0,.074)
  verts[:,2]-=np.clip((1.4-verts[:,1])*.16,0,.095)
 tris=np.array([t.vertices[:] for t in mesh.loop_triangles],np.int32)
 mat=obj.data.materials[0]
 if name=='Iride':label='Iris'
 elif name=='Viso':label='Incarnato'
 else:label=mat.name.replace(' ','')
 groups[group,label].append((verts,normals,tris,mat))
 ev.to_mesh_clear()
with tempfile.TemporaryDirectory() as temp:
 out=Path(temp)/'Frontiera.usdc'
 textures={'Incarnato':'Pelle.png','Daino':'Daino.png'}
 for tex in textures.values():shutil.copy(root/tex,out.parent/tex)
 stage=Usd.Stage.CreateNew(str(out))
 UsdGeom.SetStageMetersPerUnit(stage,1);UsdGeom.SetStageUpAxis(stage,UsdGeom.Tokens.y)
 stage.SetDefaultPrim(UsdGeom.Xform.Define(stage,'/Figure').GetPrim())
 materials={}
 for (group,label),chunks in groups.items():
  if label not in materials:
   mat=chunks[0][-1];p=mat.node_tree.nodes.get('Principled BSDF')
   material=UsdShade.Material.Define(stage,'/Figure/Looks/'+label)
   sh=UsdShade.Shader.Define(stage,material.GetPath().AppendChild('Shader'));sh.CreateIdAttr('UsdPreviewSurface')
   sh.CreateInput('diffuseColor',Sdf.ValueTypeNames.Color3f).Set(Gf.Vec3f(*p.inputs['Base Color'].default_value[:3]))
   if label in textures:
    reader=UsdShade.Shader.Define(stage,material.GetPath().AppendChild('UV'))
    reader.CreateIdAttr('UsdPrimvarReader_float2')
    reader.CreateInput('varname',Sdf.ValueTypeNames.String).Set('st')
    image=UsdShade.Shader.Define(stage,material.GetPath().AppendChild('Albedo'))
    image.CreateIdAttr('UsdUVTexture')
    image.CreateInput('file',Sdf.ValueTypeNames.Asset).Set(Sdf.AssetPath('./'+textures[label]))
    image.CreateInput('sourceColorSpace',Sdf.ValueTypeNames.Token).Set('sRGB')
    image.CreateInput('st',Sdf.ValueTypeNames.Float2).ConnectToSource(reader.ConnectableAPI(),'result')
    image.CreateInput('wrapS',Sdf.ValueTypeNames.Token).Set('repeat')
    image.CreateInput('wrapT',Sdf.ValueTypeNames.Token).Set('repeat')
    sh.GetInput('diffuseColor').ConnectToSource(image.ConnectableAPI(),'rgb')
   for attr in ['roughness','metallic']:sh.CreateInput(attr,Sdf.ValueTypeNames.Float).Set(p.inputs[attr.capitalize()].default_value)
   material.CreateSurfaceOutput().ConnectToSource(sh.ConnectableAPI(),'surface')
   materials[label]=material
  obj=UsdGeom.Mesh.Define(stage,'/Figure/'+group+'_'+label)
  pts=[];norms=[];faces=[];offset=0
  for vertices,normals,triangles,_ in chunks:
   pts.append(vertices);norms.append(normals);faces.append(triangles+offset);offset+=len(vertices)
  pts=np.vstack(pts);faces=np.vstack(faces)
  assert np.isfinite(pts).all() and faces.max()<len(pts)
  if label in textures:
   if label=='Incarnato':
    # Il volto e' in coordinate di riposo. Il dorso e' coperto dai capelli.
    uv=np.column_stack((.5+pts[:,0]/.24,(pts[:,1]-1.49)/.32))
   else:
    uv=np.column_stack(((pts[:,0]+.68*pts[:,2])*2.4,(pts[:,1]-.37*pts[:,2])*2.4))
   UsdGeom.PrimvarsAPI(obj).CreatePrimvar('st',Sdf.ValueTypeNames.TexCoord2fArray,UsdGeom.Tokens.vertex).Set(Vt.Vec2fArray.FromNumpy(uv.astype('f')))
  obj.CreatePointsAttr(Vt.Vec3fArray.FromNumpy(pts))
  obj.CreateNormalsAttr(Vt.Vec3fArray.FromNumpy(np.vstack(norms)));obj.SetNormalsInterpolation('vertex')
  obj.CreateFaceVertexCountsAttr(Vt.IntArray.FromNumpy(np.full(len(faces),3,np.int32)))
  obj.CreateFaceVertexIndicesAttr(Vt.IntArray.FromNumpy(faces.flatten()))
  obj.CreateSubdivisionSchemeAttr('none');obj.CreateDoubleSidedAttr(True)
  obj.CreateExtentAttr([Gf.Vec3f(*pts.min(axis=0).tolist()),Gf.Vec3f(*pts.max(axis=0).tolist())])
  UsdShade.MaterialBindingAPI.Apply(obj.GetPrim()).Bind(materials[label])
 stage.GetRootLayer().Save()
 target=root/'Frontiera.usdz'
 assert UsdUtils.CreateNewUsdzPackage(Sdf.AssetPath(str(out)),str(target))
 check=Usd.Stage.Open(str(target))
 print('USD',len(groups),sorted(set(g for g,l in groups)),target.stat().st_size)
 assert len([p for p in check.Traverse() if p.IsA(UsdGeom.Mesh)])==len(groups)

