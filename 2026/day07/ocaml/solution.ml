type def = At of string * int * int | Off of string * int * int * string | Btw of string * string * string

let num s =
  let s = if String.length s > 0 && s.[0] = '+' then String.sub s 1 (String.length s - 1) else s in
  int_of_string s

let coord s =
  match String.split_on_char ',' s with
  | [a; b] -> (num a, num b)
  | _ -> failwith "coord"

let () =
  let s = In_channel.input_all stdin in
  let defs = ref [] in
  List.iter (fun line ->
    let line = String.trim line in
    match String.split_on_char ' ' line with
    | [n; "is"; "at"; c] ->
      let (x, y) = coord c in defs := At (n, x, y) :: !defs
    | [n; "is"; "between"; p; "and"; q] -> defs := Btw (n, p, q) :: !defs
    | [n; "is"; o; "from"; m] ->
      let (x, y) = coord o in defs := Off (n, x, y, m) :: !defs
    | _ -> ()) (String.split_on_char '\n' s);
  let defs = List.rev !defs in
  let known : (string, int * int) Hashtbl.t = Hashtbl.create 1024 in
  let changed = ref true in
  let set n p =
    if not (Hashtbl.mem known n) then begin
      Hashtbl.replace known n p; changed := true
    end in
  let get n = Hashtbl.find_opt known n in
  while !changed do
    changed := false;
    List.iter (fun d ->
      match d with
      | At (n, x, y) -> set n (x, y)
      | Off (n, dx, dy, m) ->
        (match get m, get n with
         | Some (x, y), None -> set n (x + dx, y + dy)
         | None, Some (x, y) -> set m (x - dx, y - dy)
         | _ -> ())
      | Btw (n, p, q) ->
        (match get n, get p, get q with
         | None, Some (x1, y1), Some (x2, y2) ->
           set n ((x1 + x2) / 2, (y1 + y2) / 2)
         | Some (x, y), Some (x1, y1), None ->
           set q (2 * x - x1, 2 * y - y1)
         | Some (x, y), None, Some (x2, y2) ->
           set p (2 * x - x2, 2 * y - y2)
         | _ -> ())) defs
  done;
  (match get "SHOVEL" with
   | Some (x, y) -> Printf.printf "%d,%d\n" x y
   | None -> print_endline "-");
  match get "X" with
  | Some (x, y) -> Printf.printf "%d,%d\n" x y
  | None ->
    (* build equations over unresolved variables *)
    let eqs = ref [] in
    let add terms rx ry =
      (* terms: (name, coef); substitute known *)
      let rx = ref rx and ry = ref ry in
      let un = ref [] in
      List.iter (fun (n, c) ->
        match get n with
        | Some (x, y) ->
          rx := !rx -. c *. float_of_int x; ry := !ry -. c *. float_of_int y
        | None -> un := (n, c) :: !un) terms;
      if !un <> [] then eqs := (!un, !rx, !ry) :: !eqs in
    List.iter (fun d ->
      match d with
      | At _ -> ()
      | Off (n, dx, dy, m) ->
        add [(n, 1.0); (m, -1.0)] (float_of_int dx) (float_of_int dy)
      | Btw (n, p, q) ->
        add [(n, 2.0); (p, -1.0); (q, -1.0)] 0.0 0.0) defs;
    let eqs = Array.of_list !eqs in
    let adj : (string, int list) Hashtbl.t = Hashtbl.create 1024 in
    Array.iteri (fun i (t, _, _) ->
      List.iter (fun (n, _) ->
        let l = try Hashtbl.find adj n with Not_found -> [] in
        Hashtbl.replace adj n (i :: l)) t) eqs;
    let comp : (string, int) Hashtbl.t = Hashtbl.create 64 in
    let eqin = Hashtbl.create 64 in
    let q = Queue.create () in
    Hashtbl.replace comp "X" 0; Queue.add "X" q;
    let cnt = ref 1 in
    while not (Queue.is_empty q) do
      let v = Queue.pop q in
      List.iter (fun i ->
        if not (Hashtbl.mem eqin i) then begin
          Hashtbl.replace eqin i ();
          let (t, _, _) = eqs.(i) in
          List.iter (fun (n, _) ->
            if not (Hashtbl.mem comp n) then begin
              Hashtbl.replace comp n !cnt; incr cnt; Queue.add n q
            end) t
        end) (try Hashtbl.find adj v with Not_found -> [])
    done;
    let k = !cnt in
    let rows = Hashtbl.fold (fun i () a -> i :: a) eqin [] |> Array.of_list in
    let r = Array.length rows in
    let m = Array.init r (fun ri ->
      let (t, rx, ry) = eqs.(rows.(ri)) in
      let row = Array.make (k + 2) 0.0 in
      List.iter (fun (n, c) ->
        let j = Hashtbl.find comp n in row.(j) <- row.(j) +. c) t;
      row.(k) <- rx; row.(k + 1) <- ry; row) in
    let used = Array.make r false in
    let pivrow = Array.make k (-1) in
    for c = 0 to k - 1 do
      let best = ref (-1) and bv = ref 1e-9 in
      for i = 0 to r - 1 do
        if not used.(i) && abs_float m.(i).(c) > !bv then begin
          bv := abs_float m.(i).(c); best := i end
      done;
      if !best >= 0 then begin
        let p = !best in
        used.(p) <- true; pivrow.(c) <- p;
        let pv = m.(p).(c) in
        for j = 0 to k + 1 do m.(p).(j) <- m.(p).(j) /. pv done;
        for i = 0 to r - 1 do
          if i <> p then begin
            let f = m.(i).(c) in
            if f <> 0.0 then
              for j = 0 to k + 1 do
                m.(i).(j) <- m.(i).(j) -. f *. m.(p).(j) done
          end
        done
      end
    done;
    let ok = pivrow.(0) >= 0 &&
      (let row = m.(pivrow.(0)) in
       let good = ref true in
       for j = 1 to k - 1 do if abs_float row.(j) > 1e-7 then good := false done;
       !good) in
    if ok then begin
      let row = m.(pivrow.(0)) in
      Printf.printf "%d,%d\n"
        (int_of_float (Float.round row.(k)))
        (int_of_float (Float.round row.(k + 1)))
    end else begin
      let dh = Hashtbl.create 1024 and sh = Hashtbl.create 1024 in
      let bump h k =
        let c = try Hashtbl.find h k with Not_found -> 0 in
        Hashtbl.replace h k (c + 1) in
      Hashtbl.iter (fun _ (x, y) -> bump dh (x - y); bump sh (x + y)) known;
      let best h =
        Hashtbl.fold (fun k c (bk, bc) ->
          if c > bc || (c = bc && k < bk) then (k, c) else (bk, bc)) h (0, 0) in
      let (d, _) = best dh and (sm, _) = best sh in
      Printf.printf "%d,%d\n" ((sm + d) / 2) ((sm - d) / 2)
    end
