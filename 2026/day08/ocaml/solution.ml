let () =
  let s = In_channel.input_all stdin in
  let lines = String.split_on_char '\n' s
    |> List.map String.trim |> List.filter (fun l -> l <> "") in
  let value l =
    match String.index_opt l ':' with
    | Some i -> String.trim (String.sub l (i+1) (String.length l - i - 1))
    | None -> l in
  let vals = List.map value lines in
  let seed, start, len =
    match vals with
    | a :: b :: c :: _ -> a, int_of_string b, int_of_string c
    | _ -> failwith "bad input" in
  let len0 = String.length seed in
  let tri n = n * (n+1) / 2 in
  let rec get p =
    if p <= len0 then seed.[p-1]
    else begin
      (* smallest N with len0 + tri N >= p *)
      let lo = ref 1 and hi = ref 200_000_000 in
      while !lo < !hi do
        let m = (!lo + !hi) / 2 in
        if len0 + tri m >= p then hi := m else lo := m + 1
      done;
      let n = !lo in
      let prev = len0 + tri (n-1) in
      let k = p - prev - 1 in
      let q = 2*n - 2 - k in
      get (q+1)
    end in
  let solve st =
    String.init len (fun i -> get (st + i)) in
  print_endline (solve start);
  print_endline (solve (start + 100000000000000))
