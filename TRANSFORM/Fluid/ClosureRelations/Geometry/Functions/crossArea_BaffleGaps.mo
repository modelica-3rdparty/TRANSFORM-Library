within TRANSFORM.Fluid.ClosureRelations.Geometry.Functions;
function crossArea_BaffleGaps "Leakage area of one baffle: the gaps to the shell and to its tubes"
  extends TRANSFORM.Icons.Function;
  import Modelica.Constants.pi;
  input SI.Length d_o "Outer diameter of tubes";
  input SI.Length d_B "Diameter of holes in baffles";
  input SI.Length D_i "Inside shell diameter";
  input SI.Length D_l "Baffle diameter";
  input SI.Angle gamma "Central angle of the baffle cut, 2*acos(1 - 2*H/D_l)";
  input Real n_T "Total # of tubes (including blind and support)";
  input Real n_W "# of tubes in both windows, upper plus lower";
  output SI.Area crossArea "All gaps";
  output SI.Area crossArea_shell "Gap between baffle and shell";
  output SI.Area crossArea_tubes "Gaps between baffle and tubes";
algorithm
  crossArea_shell := pi/4*(D_i^2 - D_l^2)*(1 - gamma/(2*pi));
  crossArea_tubes := (n_T - n_W/2)*pi/4*(d_B^2 - d_o^2);
  crossArea := crossArea_shell + crossArea_tubes;
  annotation (Documentation(info="<html>
<p>Area through which fluid leaks past one single-segmental baffle [Gaddis2010, pp. 1092-1105]: <code>pi/4*(D_i^2 - D_l^2)*(1 - gamma/(2*pi))</code> to the shell and <code>(n_T - n_W/2)*pi/4*(d_B^2 - d_o^2)</code> to the tubes that pass through the baffle.</p>
<h4>References</h4>
<p>[Gaddis2010] Gaddis, E. S. and Gnielinski, V. In: <i>VDI Heat Atlas</i>, 2nd edition, 2010.</p>
</html>"));
end crossArea_BaffleGaps;
