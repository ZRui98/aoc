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

type point = int * int

let other_corners (r1, c1) (r2, c2) : point * point =
  let dr = r2 - r1 in
  let dc = c2 - c1 in
  ((r2 - dc, c2 + dr), (r1 - dc, c1 + dr))

let forms_square co_ords p1 p2 =
  p1 <> p2 &&
  let p3, p4 = other_corners p1 p2 in
  CoordSet.mem p3 co_ords && CoordSet.mem p4 co_ords

let solve ((_rows, _cols), input) =
  let coords = get_coords input in
  
  (* Helper to check if a single pair forms a valid square *)
  let is_square (r0, c0) (r1, c1) =
    let dr = r1 - r0 in
    let dc = c1 - c0 in
    let p2 = (r0 - dc, c0 + dr) in
    let p3 = (r1 - dc, c1 + dr) in
    CoordSet.mem p2 coords && CoordSet.mem p3 coords
  in

  (* Loop through all unique pairs using standard list recursion *)
  let rec count_pairs pts acc =
    match pts with
    | [] -> acc
    | p0 :: rest ->
        let new_matches =
          List.fold_left
            (fun count p1 -> if is_square p0 p1 then count + 1 else count)
            0 rest
        in
        count_pairs rest (acc + new_matches)
  in

  let total_matches = count_pairs (CoordSet.elements coords) 0 in
  total_matches / 2

let () =
  read_file "input.txt"
  |> List.iter (fun input -> Printf.printf "%d\n" (solve input))
