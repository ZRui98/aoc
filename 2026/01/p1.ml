let read_file f : int list =
  In_channel.with_open_text f In_channel.input_lines

  |> List.filter_map (fun s -> String.trim s |> int_of_string_opt)

let freqs (l : int list) : (int * int) list =
  let ft = Hashtbl.create (List.length l) in
  List.iter
    (fun v ->
      let count = Option.value (Hashtbl.find_opt ft v) ~default:0 in
      Hashtbl.replace ft v (count + 1))
    l;
  Hashtbl.to_seq ft |> List.of_seq
  |> List.sort(fun (k1, v1) (k2, v2) ->
       match Int.compare v2 v1 with
       | 0 -> Int.compare k1 k2
       | cmp -> cmp)

let () =
  let ids = read_file "input.txt" in
  let ans =
    match freqs ids with
    | (a, _) :: (b, _) :: (c, _) :: _ -> a * b * c
    | _ -> 0
  in
  Printf.printf "ans: %d\n" ans
