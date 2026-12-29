within TRANSFORM.Fluid.Volumes;
model Separator_2phaseOnly "Separator model for a volume that always holds vapor"
  // No start pressure: this port sets the flow, its pressure is that of the volume beside it
  Interfaces.FluidPort_Flow port_Liquid(redeclare package Medium = Medium) "Fluid port for the separated liquid" annotation (Placement(transformation(extent={{-50,-50},{
            -30,-30}}), iconTransformation(extent={{-50,-50},{-30,-30}})));
  extends TRANSFORM.Fluid.Volumes.MixingVolume(
    redeclare replaceable package Medium =
        Modelica.Media.Interfaces.PartialTwoPhaseMedium,
    mb=sum(port_a.m_flow) + sum(port_b.m_flow) + port_Liquid.m_flow,
    Ub=sum(H_flows_a) + sum(H_flows_b) + port_Liquid.m_flow*actualStream(
        port_Liquid.h_outflow) + Q_flow_internal + Q_gen,
    mXib={sum(mXi_flows_a[:, i]) + sum(mXi_flows_b[:, i]) + port_Liquid.m_flow*
        actualStream(port_Liquid.Xi_outflow[i]) for i in 1:Medium.nXi},
    mCb={sum(mC_flows_a[:, i]) + sum(mC_flows_b[:, i]) + port_Liquid.m_flow*
        actualStream(port_Liquid.C_outflow[i]) + mC_flow_internal[i] + mC_gen[i]
        for i in 1:Medium.nC});
  parameter SI.Efficiency eta_sep(
    min=0,
    max=1) = 0.99 "Fraction of the inflowing liquid that is separated";
  SI.MassFlowRate m_cond "Mass flow rate at port_Liquid";
  SI.MassFraction x_abs "Steam quality of the volume";
  SI.MassFraction y_in_a[nPorts_a]={noEvent(if medium.p < p_crit then max(0, min(1, (h_vsat - inStream(port_a[i].h_outflow))/max(h_vsat - h_lsat, 1e-6))) else 0) for i in 1:nPorts_a}
    "Liquid fraction of what flows in at port_a, at the pressure of the volume";
  SI.MassFraction y_in_b[nPorts_b]={noEvent(if medium.p < p_crit then max(0, min(1, (h_vsat - inStream(port_b[i].h_outflow))/max(h_vsat - h_lsat, 1e-6))) else 0) for i in 1:nPorts_b}
    "Liquid fraction of what flows in at port_b, at the pressure of the volume";
  SI.Pressure p_crit=Medium.fluidConstants[1].criticalPressure "Critical pressure";
  SI.SpecificEnthalpy h_lsat "Saturated liquid specific enthalpy";
  SI.SpecificEnthalpy h_vsat "Saturated vapor specific enthalpy";
equation
  x_abs = noEvent(if medium.p/p_crit < 1.0 then max(0.0, min(1.0, (medium.h -
    h_lsat)/max(h_vsat - h_lsat, 1e-6))) else 1.0) "Steam quality";
  h_lsat = Medium.specificEnthalpy(Medium.setBubbleState(Medium.setSat_p(medium.p)));
  h_vsat = Medium.specificEnthalpy(Medium.setDewState(Medium.setSat_p(medium.p)));
  assert(x_abs > 0, "Steam separator is full with liquid.");
  m_cond = -eta_sep*(sum({max(port_a[i].m_flow, 0)*y_in_a[i] for i in 1:nPorts_a}) + sum({max(port_b[i].m_flow, 0)*y_in_b[i] for i in 1:nPorts_b}));
  port_Liquid.m_flow = m_cond;
  port_Liquid.h_outflow = h_lsat;
  port_Liquid.Xi_outflow = medium.Xi;
  port_Liquid.C_outflow = C;
  annotation (
    defaultComponentName="volume",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={Ellipse(
          extent={{60,60},{-60,-60}},
          lineColor={0,0,0},
          fillColor={0,128,255},
          fillPattern=FillPattern.Sphere), Text(
          extent={{-151,104},{149,64}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true, showName))}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p><code>Separator</code> for a volume that always holds some vapor, with the same limits. The run stops when the volume is all liquid, where <code>Separator</code> goes on.</p>
<h4>Use</h4>
<ul>
<li>Start from wet or dry steam: set <code>p_start</code>, <code>use_T_start=false</code> and <code>h_start</code>. The default start is cold liquid, which stops the run.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/Volumes/Separator_2phaseOnly.html\">Steam separators</a> (web page).</p>
</html>"));
end Separator_2phaseOnly;
