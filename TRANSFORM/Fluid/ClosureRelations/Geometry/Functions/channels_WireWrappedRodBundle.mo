within TRANSFORM.Fluid.ClosureRelations.Geometry.Functions;
function channels_WireWrappedRodBundle
  "Flow areas and wetted perimeters of the channels in a hexagonal rod bundle with wire spacers"
  extends TRANSFORM.Icons.Function;
  input SI.Length D_rod "Rod diameter";
  input SI.Length D_wire "Wire diameter, 0 for bare rods";
  input SI.Length pitch "Distance between the rod centers";
  input SI.Length lead "Axial length of one turn of the wire, not used for bare rods";
  input SI.Length distance_wall=pitch "Rod diameter plus gap between an outer rod and the duct wall";
  output SI.Area crossAreas[3] "Flow area of one interior, one edge and one corner channel";
  output SI.Length perimeters[3] "Wetted perimeter of one interior, one edge and one corner channel";
protected
  constant Real pi=Modelica.Constants.pi;
  SI.Length a=distance_wall - D_rod/2 "Distance from the center of an outer rod to the duct wall";
  Real cosTheta=if D_wire > 0 then lead/sqrt(lead^2 + (pi*(D_rod + D_wire))^2) else 1 "Cosine of the angle between the wire and the rod axis";
  SI.Area A_wire=pi*D_wire^2/(4*cosTheta) "Section of one wire";
  SI.Length S_wire=pi*D_wire/cosTheta "Perimeter of one wire";
algorithm
  assert(pitch >= D_rod and distance_wall >= D_rod, "The rods overlap each other or the duct wall: pitch and distance_wall must not be smaller than D_rod. distance_wall is the rod diameter plus the gap to the wall.");
  crossAreas := {sqrt(3)/4*pitch^2 - pi*D_rod^2/8 - A_wire/2,
                 pitch*a - pi*D_rod^2/8 - A_wire/2,
                 a^2/sqrt(3) - pi*D_rod^2/24 - A_wire/6};
  perimeters := {pi*D_rod/2 + S_wire/2,
                 pitch + pi*D_rod/2 + S_wire/2,
                 2*a/sqrt(3) + pi*D_rod/6 + S_wire/6};
  annotation (Documentation(info="<html>
<p>Flow area and wetted perimeter of the three kinds of channel between the rods of a hexagonal bundle in a duct: interior (between three rods), edge (between two rods and the wall) and corner (between one rod and two walls). A wire that is wound around each rod keeps the rods apart [Todreas1984].</p>
<h4>Use</h4>
<ul>
<li>A bundle with <code>n</code> rings of rods around the center rod has <code>nChannels = {6*n^2,6*n,6}</code> channels. Its flow area is <code>nChannels*crossAreas</code>, its wetted perimeter <code>nChannels*perimeters</code>.</li>
</ul>
<h4>References</h4>
<p>[Todreas1984] Todreas, N. E., Cheng, S. K. and Basehore, K. <i>Coolant Mixing in LMFBR Rod Bundles and Outlet Plenum Mixing Transients</i>. Final report DOE/ET/37240-109FR, 1984. https://www.osti.gov/servlets/purl/6006053</p>
</html>"));
end channels_WireWrappedRodBundle;
