#import "@preview/based:0.1.0": base64

#let GLTF_Data = json("test.gltf")

//#GLTF_Data
#let GLTF_TypeLookup = (
  "VEC3":3,
  "VEC2":2,
  "SCALAR":1
)
#let GLTF_ComponentLookup = (
  "5126":4,
  "5123":2
)

#let GLTF_Buffer = GLTF_Data.buffers.at(0).uri
#let GLTF_Buffer = GLTF_Buffer.slice(
  GLTF_Buffer.position(",") + 1
)
#let GLTF_Buffer = base64.decode(
    GLTF_Data.buffers.at(0).uri.slice(
      GLTF_Data.buffers.at(0).uri.position(",")+1
    )
  )
#let GLTF_BufferCount = none
#let GLTF_BytesPerComponent = none
#let GLTF_BytesToConsume = none

#let GLTF_Position = ()
#let GLTF_Normal = ()
#let GLTF_Texel = ()
#let GLTF_Indexes = ()
#let GLTF_Faces = ()

#for GLTF_Accessor in GLTF_Data.accessors {
  GLTF_BufferCount = GLTF_Accessor.count
  
  GLTF_BytesPerComponent = GLTF_ComponentLookup.at(str(GLTF_Accessor.componentType))

  GLTF_BytesToConsume = GLTF_TypeLookup.at(GLTF_Accessor.type) * GLTF_BytesPerComponent
  let GLTF_ComponentCount = GLTF_TypeLookup.at(GLTF_Accessor.type)
  let GLTF_BufferView = GLTF_Data.bufferViews.at(GLTF_Accessor.bufferView)
  
  let GLTF_BufferLength = GLTF_BufferView.byteLength
  let GLTF_BufferOffset = GLTF_BufferView.byteOffset

  if GLTF_BufferLength != GLTF_BytesToConsume * GLTF_BufferCount {  
    let Error = "error: mismatch of buffer sizes " + str(GLTF_BytesToConsume * GLTF_BufferCount) + " vs " + str(GLTF_BufferLength)
    raw(Error, block: true)
  }

  let GLTF_IndexedBuffer = GLTF_Buffer.slice(GLTF_BufferOffset, GLTF_BufferOffset + GLTF_BufferLength)

  let GLTF_StartingIndex = 0
  let GLTF_EndingIndex = GLTF_BytesToConsume

  while (GLTF_EndingIndex <= GLTF_BufferLength){
    let GLTF_BufferSlice = GLTF_IndexedBuffer.slice(GLTF_StartingIndex, GLTF_EndingIndex)
    GLTF_StartingIndex += GLTF_BytesToConsume
    GLTF_EndingIndex += GLTF_BytesToConsume

    let GLTF_ComponentIndex = 0
    let floatArray = ()
    for i in range(GLTF_TypeLookup.at(GLTF_Accessor.type)){
      if GLTF_BytesPerComponent == 2{
        let int = int.from-bytes(bytes(GLTF_BufferSlice.slice(i * GLTF_BytesPerComponent,(i+1) * GLTF_BytesPerComponent)))
        GLTF_Indexes.push(int)
      }
      else {
        let float = float.from-bytes(bytes(GLTF_BufferSlice.slice(i * GLTF_BytesPerComponent,(i+1) * GLTF_BytesPerComponent)))
        floatArray.push(float)
        if i == GLTF_TypeLookup.at(GLTF_Accessor.type)-1 {
          if GLTF_Accessor.bufferView == 0 {
            GLTF_Position.push(floatArray)
          }
          else if GLTF_Accessor.bufferView == 1 {
            GLTF_Normal.push(floatArray)
          }
          else {
            GLTF_Texel.push(floatArray)
          }
        } 
      }
    }
  }
}

#for i in range(int(GLTF_Indexes.len()/3)){
  let Triangle = ()
  Triangle.push(GLTF_Position.at(GLTF_Indexes.at(i*3)))
  Triangle.push(GLTF_Position.at(GLTF_Indexes.at((i*3)+1)))
  Triangle.push(GLTF_Position.at(GLTF_Indexes.at((i*3)+2)))
  GLTF_Faces.push(Triangle)
}

//Pos : #GLTF_Position
\
//Norm : #GLTF_Normal
\
//Texel : #GLTF_Texel
\
//Faces: #GLTF_Indexes
\
//Tris: #GLTF_Faces

#let Mult_Vec4_Mat4x4(Mat, Vec) = {
  let result = ()

  for row in Mat {
    let sum = 0
    for i in range(4){
      sum += row.at(i) * Vec.at(i)
    }
    result.push(sum)
  }

  return result
}

#let Mult_3x3Mats(a, b) = {
  let resultMat = ()
  for i in range(3) {
    let resultRow = ()
    for j in range(3) {
      let result = 0
      for k in range(3) {
        result += a.at(i).at(k) * b.at(k).at(j)
      }
      resultRow.push(result)
    }
    resultMat.push(resultRow)
  }
  return resultMat
}


#let pixel-data = ((),(),(),(),(),(),(),())
#let width = 600
#let height = 600
#let yaw = -45
#for image_index in range(8) {
  
  for i in range(width*height){
    pixel-data.at(image_index).push(255)
    pixel-data.at(image_index).push(255)
    pixel-data.at(image_index).push(255)
    pixel-data.at(image_index).push(255)
  }


  let x = 300
  let y = 300
  let z = 0
  let scale = -100
  yaw = yaw + 45
  let pitch = 0
  let roll = 0



  let Ren_PitchMatrix = (
    (1,0,0),
    (0,calc.cos(pitch),-calc.sin(pitch)),
    (0,calc.sin(pitch),calc.cos(pitch))
  )
  let Ren_YawMatrix = (
    (calc.cos(yaw),0,calc.sin(yaw)),
    (0,1,0),
    (-calc.sin(pitch),0,calc.cos(yaw))
  )
  let Ren_RollMatrix = (
    (calc.cos(roll),-calc.sin(roll),0),
    (calc.sin(roll),calc.cos(roll),0),
    (0,0,1)
  )
  let Ren_ScaleMatrix = (
    (scale,0,0),
    (0,scale,0),
    (0,0,scale)
  )

  let Ren_ScaleRotMat = Mult_3x3Mats(Mult_3x3Mats(Mult_3x3Mats(Ren_PitchMatrix, Ren_YawMatrix), Ren_RollMatrix), Ren_ScaleMatrix)

  let Ren_ModelMatrix = (
    (Ren_ScaleRotMat.at(0).at(0),Ren_ScaleRotMat.at(0).at(1),Ren_ScaleRotMat.at(0).at(2),x),(Ren_ScaleRotMat.at(1).at(0),Ren_ScaleRotMat.at(1).at(1),Ren_ScaleRotMat.at(1).at(2),y),(Ren_ScaleRotMat.at(2).at(0),Ren_ScaleRotMat.at(2).at(1),Ren_ScaleRotMat.at(2).at(2),z),
    (0,0,0,1),
  )

  let Ren_ViewMatrix = (
    (1, 0, 0, 0),
    (0, 1, 0, 0),
    (0, 0, 1, 0),
    (0, 0, 0, 1),
  )

  let Ren_ProjectionMatrix = (
    (1, 0, 0, 0),
    (0, 1, 0, 0),
    (0, 0, 1, 0),
    (0, 0, 0, 1),
  )

  let Ren_Triangles = ()


  for Tri in GLTF_Faces{
    let Unrendered_Tri = Tri
    let Rendered_Tri = ()
    for Vert in Unrendered_Tri{
      Vert.push(1)
      Rendered_Tri.push(Mult_Vec4_Mat4x4(Ren_ProjectionMatrix,Mult_Vec4_Mat4x4(Ren_ViewMatrix,Mult_Vec4_Mat4x4(Ren_ModelMatrix, Vert))))
    }
    Ren_Triangles.push(Rendered_Tri)
  }

  for Tri in Ren_Triangles{
    let ScreenCords = ()
    for Vec in Tri {
      let ScreenCordX = Vec.at(0)/Vec.at(3)
      let ScreenCordY = Vec.at(1)/Vec.at(3)
      ScreenCords.push((ScreenCordX, ScreenCordY))
    } 

    for i in ( (0,1), (1,2), (2,0) ){
      let p1 = ScreenCords.at(i.at(0))
      let p2 = ScreenCords.at(i.at(1))
      let x0 = int(p1.at(0))
      let y0 = int(p1.at(1))
      let x1 = int(p2.at(0))
      let y1 = int(p2.at(1))
    
      let Dist_X = calc.abs(x1 - x0)
      let Dist_Y = -calc.abs(y1 - y0)
    
      let Step_X = if x0 < x1 {1} else {-1}
      let Step_Y = if y0 < y1 {1} else {-1}
    
      let error = Dist_X + Dist_Y
    
      while true {
        for i in range(3) {
          let PixelIdx = int((y0 * width + x0) * 4 + i)
          pixel-data.at(image_index).at(PixelIdx) = 0
        }
        if x0 == x1 and y0 == y1 {
          break
        }
    
        let error2 = 2 * error
    
        if error2 >= Dist_Y {
          error += Dist_Y
          x0 += Step_X
        }
    
        if error2 <= Dist_X {
          error += Dist_X
          y0 += Step_Y
        }
      }
    }
  }
}

#grid(
  rows: 2,
  columns: 4,
  ..pixel-data.map(pixel-data =>
  rect(
    stroke: 2pt + blue,
    radius: 4pt,
    inset: 5pt,
    image(bytes(pixel-data), format: (encoding: "rgba8", width: 600, height: 600)
  )
)))

