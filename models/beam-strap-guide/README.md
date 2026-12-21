# beam-strap-guide

Guide that sits on top of a wooden beam, between the beam and the sheetrock that lies on it (beam, guide, sheetrock). A strap (made for hanging gymnastic rings) runs through a tunnel in the guide and around the beam. Use one guide per strap, so each strap can be positioned along the beam individually.

- The guide is wider than the beam. Noses on both sides of the beam hold it in place. They are cut open where the strap leaves the tunnel.
- The top is flat, so the sheetrock rests evenly on it. Inside, the floor bows up over the beam (`bow_height`, 0 = straight) and the tunnel follows it, so the strap glides over a curve instead of two edges.
- The tunnel edges the strap touches are rounded, as are the outer edges.

## Parameters

| Parameter | Meaning |
| --- | --- |
| `beam_thickness` | Beam thickness along the strap, across its top face |
| `roof_thickness` | Roof thickness above the tunnel at its highest point, carries the sheetrock |
| `tunnel_width` | Tunnel width along the beam: strap width plus wiggle room |
| `tunnel_height` | Tunnel height: strap thickness plus room to slide |
| `floor_thickness`, `wall` | Thickness of the floor between beam and strap, and length of the guide beside the tunnel at both ends (carries the noses) |
| `nose_thickness`, `nose_depth`, `beam_tolerance` | Noses at both sides of the beam and their play |
| `beam_chamfer` | Chamfer on the edges that touch the beam (floor underside, inner nose faces) |
| `edge_radius`, `bow_height`, `strap_radius` | Rounding of outer edges, how much higher the strap runs at the beam center than at its edges, rounding of the tunnel edges |
| `print_orientation` | `true` (default): on its side, end face on the print bed. `false`: installed orientation, noses down |

The stack is beam, guide, sheetrock. The guide height above the beam follows from its layers: floor (`floor_thickness`), bow (`bow_height`), tunnel (`tunnel_height`) and roof (`roof_thickness`). The roof is thinnest at the beam center, above the highest point of the bow.

## Printing

The part is exported lying on its side: one end face (the face across the beam) on the print bed. The bow and the roundings of the tunnel then lie in the layer plane and come out smooth instead of stair-stepped. The tunnel and the gaps in the noses are bridged across their height, which is short (`tunnel_height` for the tunnel). Set `print_orientation=false` to get the installed orientation, e.g. for a preview.

Print one guide per strap.

## License

CC BY-SA 4.0, the repository default.
