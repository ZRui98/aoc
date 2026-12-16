let read_file f : ((int * int) * string list) list =
  let finalize_block acc cur =
    match cur with
    | [] -> acc
    | first_row :: _ ->
        let grid = List.rev cur in
        let rows = List.length grid in
        let cols = String.length first_row in
        ((rows, cols), grid) :: acc
  in
  In_channel.with_open_text f (fun ic ->
    let rec loop acc cur =
      match input_line ic with
      | exception End_of_file -> List.rev (finalize_block acc cur)
      | "" -> loop (finalize_block acc cur) []
      | line -> loop acc (line :: cur)
    in
    loop [] [])

module Coord = struct
  type t = int * int
  let compare = compare
end

module CoordSet = Set.Make(Coord)

let get_coords (grid : string list) : CoordSet.t =
  grid
  |> List.to_seq
  |> Seq.mapi (fun row_idx row ->
       row
       |> String.to_seqi
       |> Seq.filter_map (fun (col_idx, ch) ->
            if ch = '#' then Some (row_idx, col_idx) else None))
  |> Seq.concat
  |> CoordSet.of_seq

let count_valid rows cols f =
  Seq.init (min rows cols) (fun idx -> idx + 1)
  |> Seq.concat_map (fun l ->
       Seq.init (cols - l + 1) Fun.id
       |> Seq.concat_map (fun i ->
            Seq.init (rows - l + 1) (fun j -> (l, i, j))))
  |> Seq.filter (fun (l, i, j) -> f l i j)
  |> Seq.length

let solve ((rows, cols), input) =
  let co_ords = get_coords input in
  let ans = count_valid rows cols (fun l i j ->
    CoordSet.mem (i, j) co_ords
    && CoordSet.mem (i + l, j + l) co_ords
    && CoordSet.mem (i, j + l) co_ords
    && CoordSet.mem (i + l, j) co_ords
  ) in
  ans

let () =
  read_file "input.txt"
  |> List.iter (fun input -> Printf.printf "%d\n" (solve input))
