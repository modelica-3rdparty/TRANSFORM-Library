within TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow;
model CombiTableCurve "Table | V_flow from head | User specified table"
  extends PartialFlowChar(final checkValve=false);

   parameter Real flowChar[:,:]=fill(
       0.0,
       0,
       2) "Head [m] in column 1, volume flow rate [m3/s] in column 2";

  Modelica.Blocks.Tables.CombiTable1Dv FlowChar(table=flowChar,
      smoothness=Modelica.Blocks.Types.Smoothness.ContinuousDerivative) "Flow over head at nominal speed"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));

equation

  V_flow/FlowChar.y[1] = affinityLaw_flow;
  head/FlowChar.u[1] = affinityLaw_head;

  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end CombiTableCurve;
