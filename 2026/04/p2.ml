let read_file f : string =
  In_channel.with_open_text f In_channel.input_lines
  |> String.concat ""

let is_valid s k =
  let len = String.length s in
  let rec eval_col i acc =
    if i >= len || acc = '!' then acc
    else
      let next_acc =
        match acc, s.[i] with
        | '?', c -> c
        | cur, '?' -> cur
        | cur, c when cur = c -> cur
        | _, _ -> '!'
      in
      eval_col (i + k) next_acc
  in
  let template = String.init k (fun col -> eval_col col '?') in
  not (String.contains template '!')

let solve (s : string) =
  let len = String.length s in
  let rec find_k k =
    if k >= len then len
    else if is_valid s k then k
    else find_k (k + 1)
  in
  find_k 1

let () =
  let content = read_file "input.txt" in
  let total = solve content
  in
  Printf.printf "Total: %d\n" total
