within TRANSFORM.Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels;
model TriangularSubChannel "Subchannel | Center, edge or corner of a triangular lattice in a hexagonal duct"
  input SI.Length pitch = 2*rs_outer[end] + 0.01 "Distance between pin centers" annotation(Dialog(group="Inputs"));
  input SI.Length gap_PW = pitch - rs_outer[end] "Distance from pin center to wall: by default the gap at the wall is that between two pins" annotation(Dialog(group="Inputs",enable=if channelType=="Center" then false else true));
  input SI.Length D_wireWrap = 0 "Wire wrap diameter" annotation(Dialog(group="Inputs"));
  input SI.Length lead_wireWrap = 0.3 "Axial length of one turn of the wire, not used for bare pins" annotation(Dialog(group="Inputs"));
  extends TRANSFORM.Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels.Generic(
    final nPins = if channelType == "Corner" then 1/6 else 0.5,
    final dimension = 4*crossArea/perimeter,
    final crossArea = crossArea_int,
    final perimeter = perimeter_int,
    final perimeter_duct = if channelType == "Center" then 0 elseif channelType == "Edge" then pitch else 2*gap_PW/sqrt(3));
  parameter String channelType = "Center" "Position of the channel in the lattice" annotation(choices(choice="Center",choice="Edge",choice="Corner"),Evaluate=true);
protected
  SI.Area crossArea_int "Cross-sectional flow area";
  SI.Length perimeter_int "Wetted perimeter";
  Real cosTheta = noEvent(if D_wireWrap <= 0 then 1 else max(lead_wireWrap, Modelica.Constants.small)/sqrt(lead_wireWrap^2 + (pi*(2*rs_outer[end] + D_wireWrap))^2)) "Cosine of the angle between the wire and the pin axis";
  SI.Area A_wire = 0.25*pi*D_wireWrap^2/cosTheta "Section of one wire";
  SI.Length S_wire = pi*D_wireWrap/cosTheta "Perimeter of one wire";
equation
  assert(channelType == "Corner" or pitch >= (2*rs_outer[end] + D_wireWrap)*(1 - 1e-6), "The pins overlap: pitch must not be smaller than the pin diameter 2*rs_outer[end] and the wire diameter D_wireWrap together");
  assert(channelType == "Center" or gap_PW >= (rs_outer[end] + D_wireWrap)*(1 - 1e-6), "The pins reach into the wall: gap_PW, from the pin center to the wall, must not be smaller than rs_outer[end] and the wire diameter D_wireWrap together");
  assert(D_wireWrap <= 0 or lead_wireWrap > 0, "A wire needs lead_wireWrap above 0");
  // The same formulas as in the function channels_WireWrappedRodBundle
  if channelType == "Center" then
    crossArea_int = 0.25*sqrt(3)*pitch^2 - 0.5*(pi*rs_outer[end]^2 + A_wire);
    perimeter_int = 0.5*(2*pi*rs_outer[end] + S_wire);
  elseif channelType == "Edge" then
    crossArea_int = gap_PW*pitch - 0.5*(pi*rs_outer[end]^2 + A_wire);
    perimeter_int = pitch + 0.5*(2*pi*rs_outer[end] + S_wire);
  elseif channelType == "Corner" then
    crossArea_int = gap_PW^2/sqrt(3) - (pi*rs_outer[end]^2 + A_wire)/6;
    perimeter_int = 2*gap_PW/sqrt(3) + (2*pi*rs_outer[end] + S_wire)/6;
  else
    assert(false, "Unknown channelType: choose Center, Edge or Corner");
  end if;
  annotation (
    Documentation(info="<html>
<p>One flow channel between pins in a triangular lattice, as in a hexagonal duct: at the center between three pins, at the edge between two pins and the wall, and in the corner between one pin and two walls. The core models do not exchange coolant between neighboring channels.</p>
<h4>Equations</h4>
<p>For bare pins with the outer radius <code>r = rs_outer[end]</code>:</p>
<pre>
Center: crossArea = sqrt(3)/4*pitch^2 - pi*r^2/2,   perimeter = pi*r
Edge:   crossArea = pitch*gap_PW - pi*r^2/2,        perimeter = pitch + pi*r
Corner: crossArea = gap_PW^2/sqrt(3) - pi*r^2/6,    perimeter = 2*gap_PW/sqrt(3) + pi*r/3
</pre>
<p>A wire around each pin takes the area <code>pi/4*D_wireWrap^2/cos(a)</code> and adds the perimeter <code>pi*D_wireWrap/cos(a)</code>, shared like the pin, with the angle <code>a</code> between wire and pin.</p>
<h4>Use</h4>
<ul>
<li>The pitch must not be smaller than the diameters of pin and wire together (not used by <code>Corner</code>), and <code>gap_PW</code>, from the pin center to the wall, not smaller than the radius of the pin and the diameter of the wire (not used by <code>Center</code>). By default the gap at the wall is that between two pins.</li>
<li><code>channelType</code> fixes <code>nPins</code>: a center and an edge channel have the surface of half a pin, a corner channel that of a sixth.</li>
<li>A bundle with <code>n</code> rings of pins around the center pin has <code>6*n^2</code> center, <code>6*n</code> edge and 6 corner channels. Give the number of equal channels as <code>nParallel</code> of the core model.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Nuclear/ClosureRelations/Geometry/Models/CoreSubchannels/TriangularSubChannel.html\">Geometry of a coolant channel between fuel rods</a> (web page).</p>
</html>"));
end TriangularSubChannel;
