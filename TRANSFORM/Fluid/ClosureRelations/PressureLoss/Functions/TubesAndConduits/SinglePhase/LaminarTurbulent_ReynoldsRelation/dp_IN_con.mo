within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarTurbulent_ReynoldsRelation;
record dp_IN_con "Geometry and constants, input record of dp_DP and dp_MFLOW"
  extends TRANSFORM.Icons.Record;
  SI.Diameter diameter_a "Inner (hydraulic) diameter at port_a";
  SI.Diameter diameter_b "Inner (hydraulic) diameter at port_b";
  SI.Area crossArea_a=Modelica.Constants.pi*diameter_a^2/4
    "Inner cross section area at port_a";
  SI.Area crossArea_b=Modelica.Constants.pi*diameter_b^2/4
    "Inner cross section area at port_b";
  Real A "Constant part of fL/D + K = A + B*Re^(-C)";
  Real B "Factor of the Reynolds number dependent part of fL/D + K";
  Real C "Exponent of the Reynolds number in fL/D + K (C < 2)";
//   SI.Length length "Length of pipe";
//   SI.Length roughness_a(min=0)=2.5e-5
//     "Absolute roughness of pipe at port_a, with a default for a smooth steel pipe";
//   SI.Length roughness_b(min=0)=2.5e-5
//     "Absolute roughness of pipe at port_b, with a default for a smooth steel pipe";
//
//   SI.ReynoldsNumber Re_turbulent=4000
//     "Turbulent transition point if Re >= Re_turbulent";
  annotation (Documentation(info="<html>
<p>Input of <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarTurbulent_ReynoldsRelation.dp_DP\">dp_DP</a> and <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.LaminarTurbulent_ReynoldsRelation.dp_MFLOW\">dp_MFLOW</a>: diameters and flow areas at both ends of the pipe and the coefficients of the loss relation <code>fL/D + K = A + B*Re^(-C)</code>. For the ends of a pipe with constant area, enter the same value twice.</p>
</html>"));
end dp_IN_con;
