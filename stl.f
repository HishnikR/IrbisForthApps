
// solid ExampleObject
//   facet normal 0.0 0.0 -1.0
//     outer loop
//       vertex 0.0 0.0 0.0
//       vertex 1.0 0.0 0.0
//       vertex 0.0 1.0 0.0
//     endloop
//   endfacet
// endsolid ExampleObject

create $ModelName 256 allot
"Stl2Model" $ModelName S!
create $ModelFileName 256 allot

1000000 constant maxtriangles
int triangles

float x
float y
float z

create vertex[] maxtriangles 9 * floats allot

proc set-vertex // index, vertexnum, f: x, y, z --
   over 9 * over 3 * + 2 + vertex[] swap -th f!
   over 9 * over 3 * + 1 + vertex[] swap -th f!
   3 * swap 9 * + vertex[] swap -th f!
endproc


proc get-normal // index -- f: z, y, x
  local[
    int index
    float nx
    float ny
    float nz
    float nn
  ]local
  to index
  // aby * acz - abz * acy
  vertex[] index 9 * 4 + -th f@
  vertex[] index 9 * 1 + -th f@ f-
  vertex[] index 9 * 8 + -th f@
  vertex[] index 9 * 2 + -th f@ f- f*

  vertex[] index 9 * 5 + -th f@
  vertex[] index 9 * 2 + -th f@ f-
  vertex[] index 9 * 7 + -th f@
  vertex[] index 9 * 1 + -th f@ f- f*
  f- nx f!


  // abz * acx - abx * acz
  vertex[] index 9 * 5 + -th f@
  vertex[] index 9 * 2 + -th f@ f-
  vertex[] index 9 * 6 + -th f@
  vertex[] index 9 * 0 + -th f@ f- f*

  vertex[] index 9 * 3 + -th f@
  vertex[] index 9 * 0 + -th f@ f-
  vertex[] index 9 * 8 + -th f@
  vertex[] index 9 * 2 + -th f@ f- f*
  f- ny f!

  // abx * acy - aby * acx
  vertex[] index 9 * 3 + -th f@
  vertex[] index 9 * 0 + -th f@ f-
  vertex[] index 9 * 7 + -th f@
  vertex[] index 9 * 1 + -th f@ f- f*

  vertex[] index 9 * 4 + -th f@
  vertex[] index 9 * 1 + -th f@ f-
  vertex[] index 9 * 6 + -th f@
  vertex[] index 9 * 0 + -th f@ f- f*
  f- nz f!

  nx f@ fdup f*
  ny f@ fdup f* f+
  nz f@ fdup f* f+ fsqrt nn f!

  nz f@ nn f@ f/
  ny f@ nn f@ f/
  nx f@ nn f@ f/

endproc


create s$ 256 allot

: printf s$ swap s+ ;
: .f s$ swap %d ;
: f.f s$ %f ;
: crf s$ 0 FILE.TEXT.WRITELINE " " s$ s! ;

proc save-stl
  triangles if
  $ModelName $ModelFileName s! $ModelFileName ".stl" s+
  $ModelFileName 0 FILE.TEXT.OPENW drop
  "solid " printf $ModelName printf crf
    triangles 0 do
      "facet normal " printf i get-normal f.f f.f f.f crf
        "outer loop" printf crf
        "vertex " printf
          3 0 do
            vertex[] j 9 * i + -th f@ f.f
          loop crf
        "vertex " printf
          3 0 do
            vertex[] j 9 * 3 + i + -th f@ f.f
          loop crf
        "vertex " printf
          3 0 do
            vertex[] j 9 * 6 + i + -th f@ f.f
          loop crf

        "endloop" printf crf
      "endfacet" printf crf
    loop
  "endsolid " printf $ModelName printf crf
  0 FILE.TEXT.CLOSE drop
  then
endproc

proc goto
  z f! y f! x f!
endproc

proc brus
  local[
    float dx
    float dy
    float dz
  ]local
  dz f! dy f! dx f!

  // низ
  triangles 0 x f@ y f@ z f@ set-vertex
  triangles 1 x f@ dx f@ f+ y f@ dy f@ f+ z f@ set-vertex
  triangles 2 x f@ dx f@ f+ y f@ z f@ set-vertex
  triangles 1 + to triangles

  triangles 0 x f@ y f@ dy f@ f+ z f@ set-vertex
  triangles 1 x f@ dx f@ f+ y f@ dy f@ f+ z f@ set-vertex
  triangles 2 x f@ y f@ z f@ set-vertex
  triangles 1 + to triangles

  // верх
  triangles 0 x f@ y f@ z f@ dz f@ f+ set-vertex
  triangles 1 x f@ dx f@ f+ y f@ z f@ dz f@ f+ set-vertex
  triangles 2 x f@ dx f@ f+ y f@ dy f@ f+ z f@ dz f@ f+ set-vertex
  triangles 1 + to triangles

  triangles 0 x f@ y f@ z f@ dz f@ f+ set-vertex
  triangles 1 x f@ dx f@ f+ y f@ dy f@ f+ z f@ dz f@ f+ set-vertex
  triangles 2 x f@ y f@ dy f@ f+ z f@ dz f@ f+ set-vertex
  triangles 1 + to triangles

  // фронт
  triangles 0 x f@ y f@ z f@ set-vertex
  triangles 1 x f@ dx f@ f+ y f@ z f@ set-vertex
  triangles 2 x f@ dx f@ f+ y f@ z f@ dz f@ f+ set-vertex
  triangles 1 + to triangles

  triangles 0 x f@ y f@ z f@ set-vertex
  triangles 1 x f@ dx f@ f+ y f@ z f@ dz f@ f+ set-vertex
  triangles 2 x f@ y f@ z f@ dz f@ f+ set-vertex
  triangles 1 + to triangles

  // тыл
  triangles 0 x f@ y f@ dy f@ f+ z f@ set-vertex
  triangles 1 x f@ y f@ dy f@ f+ z f@ dz f@ f+ set-vertex
  triangles 2 x f@ dx f@ f+ y f@ dy f@ f+ z f@ dz f@ f+ set-vertex
  triangles 1 + to triangles

  triangles 0 x f@ y f@ dy f@ f+ z f@ set-vertex
  triangles 1 x f@ dx f@ f+ y f@ dy f@ f+ z f@ dz f@ f+ set-vertex
  triangles 2 x f@ dx f@ f+ y f@ dy f@ f+ z f@ set-vertex
  triangles 1 + to triangles

  // слева
  triangles 0 x f@ y f@ z f@ set-vertex
  triangles 1 x f@ y f@ dy f@ f+ z f@ dz f@ f+ set-vertex
  triangles 2 x f@ y f@ dy f@ f+ z f@ set-vertex
  triangles 1 + to triangles

  triangles 0 x f@ y f@ z f@ set-vertex
  triangles 1 x f@ y f@ z f@ dz f@ f+ set-vertex
  triangles 2 x f@ y f@ dy f@ f+ z f@ dz f@ f+ set-vertex
  triangles 1 + to triangles

  // справа
  triangles 0 x f@ dx f@ f+ y f@ z f@ set-vertex
  triangles 1 x f@ dx f@ f+ y f@ dy f@ f+ z f@ set-vertex
  triangles 2 x f@ dx f@ f+ y f@ dy f@ f+ z f@ dz f@ f+ set-vertex
  triangles 1 + to triangles

  triangles 0 x f@ dx f@ f+ y f@ z f@ set-vertex
  triangles 1 x f@ dx f@ f+ y f@ dy f@ f+ z f@ dz f@ f+ set-vertex
  triangles 2 x f@ dx f@ f+ y f@ z f@ dz f@ f+ set-vertex
  triangles 1 + to triangles

endproc

proc test
0 0 0.0 0.0 0.0 set-vertex
0 1 1.0 0.0 0.0 set-vertex
0 2 1.0 0.0 1.0 set-vertex


1 0 0.0 0.0 0.0 set-vertex
1 1 1.0 0.0 0.0 set-vertex
1 2 1.0 0.0 1.0 set-vertex


2 0 1.0 0.0 0.0 set-vertex
2 1 1.0 1.0 0.0 set-vertex
2 2 1.0 0.0 1.0 set-vertex


3 0 0.0 0.0 0.0 set-vertex
3 1 1.0 0.0 1.0 set-vertex
3 2 1.0 1.0 0.0 set-vertex

4 to triangles
endproc

0.0 0.0 0.0 goto
100.0 50.0 5.0 brus

0.0 0.0 5.0 goto
10.0 50.0 5.0 brus


"Export stl.." print
save-stl
" ok." print cr



