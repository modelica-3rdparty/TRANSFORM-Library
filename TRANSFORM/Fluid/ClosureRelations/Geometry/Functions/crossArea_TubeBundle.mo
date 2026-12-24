within TRANSFORM.Fluid.ClosureRelations.Geometry.Functions;
function crossArea_TubeBundle "Flow area between the tubes of a baffled shell in one baffle spacing"
  extends TRANSFORM.Icons.Function;
  input SI.Length S "Distance between baffles";
  input SI.Length e1 "Space between tubes and shell";
  input Real nes "# of shortest connections connecting neighboring tubes";
  input SI.Length e "Gap between neighboring tubes, from gap_TubeRow";
  output SI.Area crossArea "Flow area along the center line of the shell";
algorithm
  crossArea := S*(2*e1 + nes*e);
  assert(crossArea > 0, "Baffled shell: no flow area between the tubes. S and nes must be larger than 0, and e1 not negative.");
  annotation (Documentation(info="<html>
<p>Flow area at the center line of the shell between two neighboring baffles [Gaddis2010, pp. 1092-1105]: <code>S*(2*e1 + nes*e)</code>.</p>
<h4>References</h4>
<p>[Gaddis2010] Gaddis, E. S. and Gnielinski, V. In: <i>VDI Heat Atlas</i>, 2nd edition, 2010.</p>
</html>"));
end crossArea_TubeBundle;
