let read_file f : string list =
  In_channel.with_open_text f In_channel.input_lines

(* roygbv *)
let dist_to i c : int =
  match String.index_opt "roygbv" c with
  | Some ii -> if i < ii then ii - i else ii - i + 6
  | _ -> failwith "Invalid character"

let find_dist instructions: int = 
  let (pos, dist) = String.fold_left (fun (pos, dist) c ->
    let n_dist = dist_to pos c in
    ((pos + n_dist) mod 6, dist + n_dist) 
  ) (0, 0) instructions in
  dist

let () =
  let contents = read_file "input.txt" in
  List.iter (
    fun instructions ->
      let dist = find_dist instructions in
      Printf.printf "instructions: %s\nans: %d\n" instructions dist
  ) contents
