within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger;
model CompactPlateHX "Compact plate heat exchanger | One unit of channels"
  input SI.Length height_tube=0.01 "Height of a tube channel"
    annotation (Dialog(group="Inputs"));
  input SI.Length height_shell=height_tube "Height of a shell channel"
    annotation (Dialog(group="Inputs"));
  input SI.Length width=0 "Channel width"
    annotation (Dialog(group="Inputs"));
  input SI.Length length=1.0 "Channel length"
    annotation (Dialog(group="Inputs"));
  // The shell side is one flow through all shell channels of the unit, so its areas and perimeter are totals.
  extends StraightPipeHX(
    final nTubes=if plateStructure == "Tube-Shell-Tube" then 2
         elseif plateStructure == "Shell-Tube-Shell" then 1
         else nPairs,
    surfaceArea_tube={if i == 1 then (if plateStructure == "Tube-Shell-Tube" then width*
        length*(2*nTubes - 2)/nTubes elseif plateStructure == "Shell-Tube-Shell"
         then width*length*2 else width*length*(2*nTubes - 1)/nTubes) else 0 for i in 1:nSurfaces_tube},
    surfaceArea_shell={if i == 1 then (if plateStructure == "Shell-Tube-Shell" then width*
        length*(2*nShells - 2) elseif plateStructure == "Tube-Shell-Tube"
         then width*length*2 else width*length*(2*nShells - 1)) else 0 for i in 1:nSurfaces_shell},
    final dimension_tube=4*crossArea_tube/perimeter_tube,
    final crossArea_tube=width*height_tube,
    final perimeter_tube=2*width + 2*height_tube,
    final length_tube=length,
    final dimension_shell=4*crossArea_shell/perimeter_shell,
    final crossArea_shell=nShells*width*height_shell,
    final perimeter_shell=nShells*(2*width + 2*height_shell),
    final length_shell=length,
    use_flatWall=true,
    widths_wall=fill(if plateStructure == "Tube-Shell-Tube" then width elseif plateStructure == "Shell-Tube-Shell"
         then 2*width else width*(2*nPairs - 1)/nPairs, nV));
  parameter String plateStructure="Tube-Shell" "Order of the channels in one unit" annotation (choices(
      choice="Tube-Shell-Tube",
      choice="Tube-Shell",
      choice="Shell-Tube-Shell"));
  parameter Integer nPairs(min=1)=1 "# of channel pairs stacked in one unit, for Tube-Shell"
    annotation (Dialog(enable=plateStructure == "Tube-Shell"));
//   parameter Real nChannels(min=2) = 2
//     "# of overall channels (i.e., tube and shell)";
  final parameter Real nShells=if plateStructure == "Tube-Shell-Tube" then
      nTubes - 1 elseif plateStructure == "Shell-Tube-Shell" then nTubes + 1
       else nTubes "# of shell channels in one unit";
//   extends PartialHeatExchanger(
//     final nTubes=if plateStructure == "Tube-Shell-Tube" then ceil(nChannels/2)
//          elseif plateStructure == "Shell-Tube-Shell" then floor(nChannels/2)
//          else nChannels/2,
//     surfaceArea_tubeSide=if plateStructure == "Tube-Shell-Tube" then width*
//         length*(2*nTubes - 2)/nTubes elseif plateStructure == "Shell-Tube-Shell"
//          then width*length*2 else width*length*(2*nTubes - 1)/nTubes,
//     surfaceArea_shellSide=if plateStructure == "Shell-Tube-Shell" then width*
//         length*(2*nShells - 2)/nShells elseif plateStructure == "Tube-Shell-Tube"
//          then width*length*2 else width*length*(2*nShells - 1)/nShells,
//     final use_Dimension_tube=false,
//     final dimension_tube=4*crossArea_tube/perimeter_tube,
//     final crossArea_tube=width*height_tube,
//     final perimeter_tube=2*width + 2*height_tube,
//     final length_tube=length,
//     final use_Dimension_shell=false,
//     final dimension_shell=4*crossArea_shell/perimeter_shell,
//     final crossArea_shell=width*height_shell,
//     final perimeter_shell=2*width + 2*height_shell,
//     final length_shell=length);
//
//   final parameter Real nShells=if plateStructure == "Tube-Shell-Tube" then
//       nTubes - 1 elseif plateStructure == "Shell-Tube-Shell" then nTubes + 1
//        else nTubes "# of shell channels";
//
// equation
//   if plateStructure == "Tube-Shell-Tube" or plateStructure == "Shell-Tube-Shell"
//        then
//     assert(nChannels > 2, "For plateStructure='Tube-Shell-Tube' or 'Shell-Tube-Shell' , nChannels must be > 2");
//   elseif plateStructure == "Tube-Shell" then
//     assert(rem(nChannels, 2) == 0, "For plateStructure='Tube-Shell', rem(nChannels,2) must be zero");
//   end if;
equation
  assert(nPairs == 1 or plateStructure == "Tube-Shell", "CompactPlateHX: nPairs > 1 needs plateStructure = Tube-Shell");
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>One unit of the heat exchanger, a stack of channels in the order of <code>plateStructure</code>; the number of units is <code>nParallel</code> of the heat exchanger. Heat passes between the channels of a unit only, not through its outer faces to the next unit.</p><p>For a stack of alternating channels, use Tube-Shell with <code>nPairs</code> pairs in one unit: heat then passes through all <code>2*nPairs - 1</code> plates between channels.</p><p>The wall is flat, with the area of the plates between the channels. The outer plates of a unit are not included.</p>
</html>"));
end CompactPlateHX;
