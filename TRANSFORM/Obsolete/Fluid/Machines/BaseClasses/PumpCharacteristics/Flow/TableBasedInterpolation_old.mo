within TRANSFORM.Obsolete.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow;
model TableBasedInterpolation_old
  extends TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.PartialFlowChar(final checkValve=false);

   parameter Real flowChar[:,:]=fill(
       0.0,
       0,
       2);

  Modelica.Blocks.Tables.CombiTable1Dv FlowChar(table=flowChar,
      smoothness=Modelica.Blocks.Types.Smoothness.ContinuousDerivative)
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));

equation

  V_flow*N = FlowChar.y[1];
  FlowChar.u[1]*N^2 = head;

  annotation (obsolete="Obsolete model - removed in 1.5.0; use TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.CombiTableCurve",
    Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Obsolete: it scales the table with speed the wrong way (it solves <code>V_flow*N = f(head/N^2)</code>). It is kept so that older models still work and will be removed in 1.5.0. Use <code>TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.CombiTableCurve</code>.</p>
</html>"));
end TableBasedInterpolation_old;
