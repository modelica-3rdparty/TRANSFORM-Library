within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarAndQuadraticTurbulent_MSL;
record dp_IN_con "Geometry and constants, input record of dp_DP and dp_MFLOW"
import Modelica.Constants.pi;
  extends TRANSFORM.Icons.Record;
  SI.Diameter diameter_a "Inner (hydraulic) diameter at port_a";
  SI.Diameter diameter_b "Inner (hydraulic) diameter at port_b";
  SI.Area crossArea_a=Modelica.Constants.pi*diameter_a^2/4
    "Inner cross section area at port_a (not used)";
  SI.Area crossArea_b=Modelica.Constants.pi*diameter_b^2/4
    "Inner cross section area at port_b (not used)";
  SI.Length length "Length of pipe";
  SI.Length roughness_a(min=0)=2.5e-5
    "Absolute roughness of pipe at port_a, with a default for a smooth steel pipe";
  SI.Length roughness_b(min=0)=2.5e-5
    "Absolute roughness of pipe at port_b, with a default for a smooth steel pipe";
  SI.ReynoldsNumber Re_turbulent=4000
    "Turbulent transition point if Re >= Re_turbulent";
  annotation (Documentation(info="<html>
<p>Input of <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarAndQuadraticTurbulent_MSL.dp_DP\">dp_DP</a> and <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarAndQuadraticTurbulent_MSL.dp_MFLOW\">dp_MFLOW</a>: diameter, flow area and roughness at both ends of the pipe, its length and the Reynolds number above which the flow is turbulent. Flow models fill it from their geometry.</p>
<p>The flow areas have no effect here; the functions use the diameters.</p>
</html>"));
end dp_IN_con;
