within TRANSFORM.Fluid.FittingsAndResistances;
model SpecifiedResistance "Linear pressure loss model with a user specified resistance"
  extends BaseClasses.PartialResistance;
  input SItf.HydraulicResistance R "Hydraulic resistance" annotation(Dialog(group="Inputs"));
equation
  port_a.m_flow*R = port_a.p-port_b.p;
  annotation (defaultComponentName="resistance",
        Icon(coordinateSystem(preserveAspectRatio=false), graphics={Text(
          extent={{-30,-50},{30,-70}},
          textColor={0,0,0},
          textString="Set R")}),
        Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Pressure loss in proportion to the mass flow rate, with a resistance that you give. <code>NominalLoss</code> has a loss that grows with the square of the flow.</p>
<h4>Equations</h4>
<pre>port_a.p - port_b.p = R*port_a.m_flow</pre>
<h4>Use</h4>
<ul>
<li>To replace a loss known at one operating point, set <code>R</code> to the pressure drop over the mass flow rate there. At any other flow the loss differs from that of a turbulent flow.</li>
<li><code>R</code> may be an expression that changes during a run. Zero joins the two pressures.</li>
</ul>
</html>"));
end SpecifiedResistance;
