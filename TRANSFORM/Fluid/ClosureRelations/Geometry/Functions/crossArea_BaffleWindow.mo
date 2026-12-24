within TRANSFORM.Fluid.ClosureRelations.Geometry.Functions;
function crossArea_BaffleWindow "Free flow area of one window of a single-segmental baffle"
  extends TRANSFORM.Icons.Function;
  import Modelica.Constants.pi;
  input SI.Length d_o "Outer diameter of tubes";
  input SI.Length D_i "Inside shell diameter";
  input SI.Length D_l "Baffle diameter";
  input SI.Length H "Height of baffle cut";
  input Real n_W "# of tubes in both windows, upper plus lower";
  output SI.Area crossArea "Area of the window without its tubes";
protected
  SI.Angle gamma = 2*Modelica.Math.acos(1 - 2*H/D_l) "Central angle of the baffle cut";
algorithm
  crossArea := D_i^2*gamma/8 - (D_l - 2*H)*D_l/4*Modelica.Math.sin(gamma/2) - pi/4*d_o^2*n_W/2;
  assert(crossArea > 0, "Baffled shell: no free area in the windows. Check the baffle cut H and the tubes n_W, which counts both windows together.");
  annotation (Documentation(info="<html>
<p>Area between the shell and the cut edge of a baffle, less the tubes in it [Gaddis2010, pp. 1092-1105]: <code>D_i^2*gamma/8 - (D_l - 2*H)*D_l*sin(gamma/2)/4 - pi/4*d_o^2*n_W/2</code> with the central angle of the cut, <code>gamma = 2*acos(1 - 2*H/D_l)</code>.</p>
<h4>References</h4>
<p>[Gaddis2010] Gaddis, E. S. and Gnielinski, V. In: <i>VDI Heat Atlas</i>, 2nd edition, 2010.</p>
</html>"));
end crossArea_BaffleWindow;
