exception Fail

type state = { st : Bytes.t; par : int array; sz : int array }

let () =
  let inp = In_channel.input_all stdin in
  let lines = List.filter (fun s -> String.length s > 0)
      (List.map String.trim (String.split_on_char '\n' inp)) in
  let g = Array.of_list lines in
  let h = Array.length g and w = String.length g.(0) in
  let n = h * w in
  let ch i = g.(i / w).[i mod w] in
  let total = ref 0 in
  for i = 0 to n - 1 do if ch i <> '#' then incr total done;
  let total = !total in
  let nb = Array.make (n*4) (-1) and eg = Array.make (n*4) (-1) in
  for i = 0 to n - 1 do
    let r = i / w and c = i mod w in
    if r > 0 then (nb.(i*4) <- i - w; eg.(i*4) <- 2*(i-w)+1);
    if c < w-1 then (nb.(i*4+1) <- i+1; eg.(i*4+1) <- 2*i);
    if r < h-1 then (nb.(i*4+2) <- i+w; eg.(i*4+2) <- 2*i+1);
    if c > 0 then (nb.(i*4+3) <- i-1; eg.(i*4+3) <- 2*(i-1))
  done;
  let cyc = ref false in
  let q = Queue.create () in
  let rec find s x =
    if s.par.(x) = x then x
    else begin let r = find s s.par.(x) in s.par.(x) <- r; r end in
  let set s e v =
    let cur = Char.code (Bytes.get s.st e) in
    if cur = v then ()
    else if cur <> 2 then raise Fail
    else begin
      Bytes.set s.st e (Char.chr v);
      let i = e / 2 in
      let j = if e land 1 = 0 then i + 1 else i + w in
      Queue.add i q; Queue.add j q;
      if v = 1 && !cyc then begin
        let a = find s i and b = find s j in
        if a = b then (if s.sz.(a) <> total then raise Fail)
        else begin
          s.par.(a) <- b; s.sz.(b) <- s.sz.(a) + s.sz.(b)
        end
      end
    end in
  let check s i =
    if ch i <> '#' then begin
      let y = ref 0 and u = ref 0 in
      for k = 0 to 3 do
        let e = eg.(i*4+k) in
        if e >= 0 then begin
          let v = Char.code (Bytes.get s.st e) in
          if v = 1 then incr y else if v = 2 then incr u
        end
      done;
      if !y > 2 || !y + !u < 2 then raise Fail;
      if !u > 0 then begin
        if !y = 2 then
          for k = 0 to 3 do
            let e = eg.(i*4+k) in
            if e >= 0 && Bytes.get s.st e = '\002' then set s e 0
          done
        else if !y + !u = 2 then
          for k = 0 to 3 do
            let e = eg.(i*4+k) in
            if e >= 0 && Bytes.get s.st e = '\002' then set s e 1
          done
      end
    end in
  let propagate s =
    try
      while not (Queue.is_empty q) do check s (Queue.pop q) done
    with Fail -> Queue.clear q; raise Fail in
  let conn c = match c with
    | '|' -> [|true;false;true;false|]
    | '-' -> [|false;true;false;true|]
    | 'F' -> [|false;true;true;false|]
    | '7' -> [|false;false;true;true|]
    | 'L' -> [|true;true;false;false|]
    | 'J' -> [|true;false;false;true|]
    | _ -> [|false;false;false;false|] in
  let init c =
    cyc := c;
    Queue.clear q;
    let s = { st = Bytes.make (2*n) '\002'; par = Array.init n (fun i -> i);
              sz = Array.make n 1 } in
    for e = 0 to 2*n-1 do
      let i = e / 2 in
      let r = i / w and cc = i mod w in
      let ok = if e land 1 = 0 then cc + 1 < w else r + 1 < h in
      let j = if e land 1 = 0 then i + 1 else i + w in
      if not ok || ch i = '#' || ch j = '#' then Bytes.set s.st e '\000'
    done;
    for i = 0 to n - 1 do
      let c = ch i in
      if c <> '#' && c <> '.' then begin
        let a = conn c in
        for k = 0 to 3 do
          let e = eg.(i*4+k) in
          if a.(k) then (if e < 0 then raise Fail else set s e 1)
          else if e >= 0 then set s e 0
        done
      end
    done;
    for i = 0 to n - 1 do Queue.add i q done;
    s in
  let score s =
    let sum = ref 0 in
    for i = 0 to n - 1 do
      if ch i <> '#' then begin
        let m = Array.make 4 false and y = ref 0 in
        for k = 0 to 3 do
          let e = eg.(i*4+k) in
          if e >= 0 && Bytes.get s.st e = '\001' then (m.(k) <- true; incr y)
        done;
        if !y = 2 then begin
          let base =
            if m.(0) && m.(2) then 2
            else if m.(1) && m.(3) then 3
            else if m.(2) && m.(1) then 5
            else if m.(2) && m.(3) then 7
            else if m.(0) && m.(1) then 11
            else 13 in
          sum := !sum + base * (1 + i / w + 1000 * (i mod w))
        end
      end
    done;
    !sum in
  let s1 = init false in
  propagate s1;
  let p1 = score s1 in
  let copy s = { st = Bytes.copy s.st; par = Array.copy s.par; sz = Array.copy s.sz } in
  let rec solve s =
    match (try propagate s; true with Fail -> false) with
    | false -> None
    | true ->
      let e = ref (-1) in
      let k = ref 0 in
      let len = 2*n in
      while !e < 0 && !k < len do
        if Bytes.get s.st !k = '\002' then e := !k;
        incr k
      done;
      if !e < 0 then Some s
      else begin
        let e = !e in
        let s2 = copy s in
        let r =
          try set s2 e 1; solve s2
          with Fail -> Queue.clear q; None in
        match r with
        | Some _ -> r
        | None ->
          (try set s e 0; solve s with Fail -> Queue.clear q; None)
      end in
  let p2 =
    match (try solve (init true) with Fail -> None) with
    | Some s -> score s
    | None -> 0 in
  Printf.printf "%d\n%d\n" p1 p2
