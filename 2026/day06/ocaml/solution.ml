let () =
  let s = In_channel.input_all stdin in
  let lines = List.filter (fun l -> String.trim l <> "") (String.split_on_char '\n' s) in
  let edges = ref [] in
  let mx = ref 0 in
  List.iter (fun l ->
    let l = String.trim l in
    match String.index_opt l '-' with
    | None -> ()
    | Some i ->
      let a = int_of_string (String.trim (String.sub l 0 i)) in
      let rest = String.sub l (i+1) (String.length l - i - 1) in
      if a > !mx then mx := a;
      List.iter (fun t ->
        let b = int_of_string (String.trim t) in
        if b > !mx then mx := b;
        edges := (a,b) :: !edges) (String.split_on_char ',' rest)) lines;
  let n = !mx + 1 in
  let adj = Array.make n [] in
  List.iter (fun (a,b) ->
    adj.(a) <- b :: adj.(a);
    adj.(b) <- a :: adj.(b)) !edges;
  for i = 0 to n-1 do adj.(i) <- List.sort_uniq compare adj.(i) done;
  let bfs src =
    let d = Array.make n (-1) in
    let q = Array.make n 0 in
    let h = ref 0 and t = ref 0 in
    d.(src) <- 0; q.(0) <- src; t := 1;
    while !h < !t do
      let u = q.(!h) in incr h;
      List.iter (fun v ->
        if d.(v) < 0 then begin
          d.(v) <- d.(u) + 1; q.(!t) <- v; incr t end) adj.(u)
    done;
    d in
  let corners = ref [] in
  for i = n-1 downto 0 do
    if List.length adj.(i) = 2 then corners := i :: !corners
  done;
  let a = List.hd !corners in
  let da = bfs a in
  let far = List.fold_left (fun m c -> max m da.(c)) 0 !corners in
  let m = far / 2 in
  let b = List.find (fun c -> da.(c) = m) !corners in
  let db = bfs b in
  let center = ref (-1) in
  for i = 0 to n-1 do
    if da.(i) = m && db.(i) = m then center := i
  done;
  Printf.printf "%d\n" !center;
  let loc i =
    let y = (da.(i) + db.(i) - m) / 2 in
    (da.(i) - y, y) in
  let tr k (x,y) =
    let (x,y) = if k land 1 = 1 then (y,x) else (x,y) in
    ((if k land 2 <> 0 then -x else x), (if k land 4 <> 0 then -y else y)) in
  let targets = [(1,(47,30)); (2,(29,59)); (3,(56,35))] in
  let res = ref "" in
  for k = 0 to 7 do
    if !res = "" then begin
      let (_, (tx,ty)) = List.hd targets in
      let (px,py) = tr k (loc 1) in
      let ox = tx - px and oy = ty - py in
      let good = List.for_all (fun (id,(gx,gy)) ->
        let (qx,qy) = tr k (loc id) in
        qx + ox = gx && qy + oy = gy) targets in
      if good then begin
        let (qx,qy) = tr k (loc 2026) in
        res := Printf.sprintf "%d,%d" (qx+ox) (qy+oy)
      end
    end
  done;
  print_endline !res
