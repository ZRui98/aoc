let read_file f : string list =
  In_channel.with_open_text f In_channel.input_lines

(* roygbv *)
let freqs (l : string) : (char, int) Hashtbl.t =
  let ft = Hashtbl.create 6 in
  String.iter
    (fun v ->
      let count = Option.value (Hashtbl.find_opt ft v) ~default:0 in
      Hashtbl.replace ft v (count + 1))
  l;
  ft

let () =
  let contents = read_file "input.txt" in
  List.iter (
    fun instructions ->
      let f = freqs instructions in
      let (ans, _) = String.fold_left(fun (acc, p) c ->
        match Hashtbl.find_opt f c with
        | Some i -> (acc + (6 - p) + (i - 1) * 6, 1)
        | None -> (acc, p + 1)
      ) (0, 0) "rvbgyo" in
      Printf.printf "instructions: %s\nans: %d\n" instructions ans
  ) contents
