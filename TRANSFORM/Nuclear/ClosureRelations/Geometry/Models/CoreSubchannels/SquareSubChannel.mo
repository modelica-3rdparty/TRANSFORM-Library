within TRANSFORM.Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels;
model SquareSubChannel "Subchannel | Center, edge or corner of a square lattice"
  input SI.Length pitch = 2*rs_outer[end] + 0.01 "Distance between pin centers" annotation(Dialog(group="Inputs"));
  input SI.Length gap_PW = 0.5*pitch "Distance from pin center to wall" annotation(Dialog(group="Inputs",enable=if channelType=="Center" then false else true));
  extends TRANSFORM.Nuclear.ClosureRelations.Geometry.Models.CoreSubchannels.Generic(
    final nPins = if channelType == "Center" then 1.0 elseif channelType == "Edge" then 0.5 else 0.25,
    final dimension = 4*crossArea/perimeter,
    final crossArea = crossArea_int,
    final perimeter = perimeter_int,
    final perimeter_duct = if channelType == "Center" then 0 elseif channelType == "Edge" then pitch else 2*gap_PW);
  parameter String channelType = "Center" "Position of the channel in the lattice" annotation(choices(choice="Center",choice="Edge",choice="Corner"),Evaluate=true);
protected
  SI.Area crossArea_int "Cross-sectional flow area";
  SI.Length perimeter_int "Wetted perimeter";
equation
  assert(channelType == "Corner" or pitch >= 2*rs_outer[end], "The pins overlap: pitch must not be smaller than the pin diameter 2*rs_outer[end]");
  assert(channelType == "Center" or gap_PW >= rs_outer[end], "The pins reach into the wall: gap_PW, from the pin center to the wall, must not be smaller than rs_outer[end]");
  if channelType == "Center" then
    //nPins = 1;
    crossArea_int = pitch^2 - pi*rs_outer[end]^2;
    perimeter_int = 2*pi*rs_outer[end];
  elseif channelType == "Edge" then
    //nPins = 0.5;
    crossArea_int = gap_PW*pitch - 0.5*pi*rs_outer[end]^2;
    perimeter_int = pitch + pi*rs_outer[end];
  elseif channelType == "Corner" then
    //nPins = 0.25;
    crossArea_int = gap_PW*gap_PW - 0.25*pi*rs_outer[end]^2;
    perimeter_int = 2*gap_PW + 0.5*pi*rs_outer[end];
  else
    assert(false,"Unknown channel type");
  end if;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>One flow channel between pins in a square lattice: at the center it has the surface of one whole pin, at the edge of half a pin and in the corner of a quarter. The core models do not exchange coolant between neighboring channels.</p>
<h4>Equations</h4>
<p>With the outer pin radius <code>r = rs_outer[end]</code>:</p>
<pre>
Center: crossArea = pitch^2 - pi*r^2,           perimeter = 2*pi*r
Edge:   crossArea = pitch*gap_PW - pi*r^2/2,    perimeter = pitch + pi*r
Corner: crossArea = gap_PW^2 - pi*r^2/4,        perimeter = 2*gap_PW + pi*r/2
</pre>
<h4>Use</h4>
<ul>
<li>The pitch must not be smaller than the pin diameter (not used by <code>Corner</code>), and <code>gap_PW</code>, from the pin center to the wall, not smaller than the radius (not used by <code>Center</code>).</li>
<li><code>channelType</code> fixes <code>nPins</code>. For a core of pins without ducts take <code>Center</code>, with the number of heated pins as <code>nParallel</code> of the core model.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Nuclear/ClosureRelations/Geometry/Models/CoreSubchannels/SquareSubChannel.html\">Geometry of a coolant channel between fuel rods</a> (web page).</p>
</html>"));
end SquareSubChannel;
