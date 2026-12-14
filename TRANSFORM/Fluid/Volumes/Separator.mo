within TRANSFORM.Fluid.Volumes;
model Separator "Volume model with separation of liquid from the inflow"
  Interfaces.FluidPort_Flow port_Liquid(redeclare package Medium = Medium, p(
        start=p_start)) "Fluid port for the separated liquid" annotation (Placement(transformation(extent={{-50,-50},{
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
  input SI.Efficiency eta_sep(
    min=0,
    max=1) = 1.0 "Fraction of the liquid in the inflow that is separated" annotation(Dialog(group="Inputs"));
  parameter Boolean portMixed = false "= true to count the net inflow of a port, false each inflow" annotation(Dialog(tab="Advanced"));
  SI.MassFlowRate m_flow_liquid "Mass flow rate at port_Liquid";
  SI.MassFlowRate m_flow_a_inflow "Inflow at port_a used for the separation";
  SI.MassFlowRate m_flow_b_inflow "Inflow at port_b used for the separation";
  SI.MassFraction x_abs "Steam quality of the volume";
  SI.Pressure p_crit=Medium.fluidConstants[1].criticalPressure "Critical pressure";
  SI.SpecificEnthalpy h_lsat "Saturated liquid specific enthalpy";
  SI.SpecificEnthalpy h_vsat "Saturated vapor specific enthalpy";
equation
  x_abs = noEvent(if medium.p/p_crit < 1.0 then max(0.0, min(1.0, (medium.h -
    h_lsat)/max(h_vsat - h_lsat, 1e-6))) else 1.0) "Steam quality";
  h_lsat = Medium.specificEnthalpy(Medium.setBubbleState(Medium.setSat_p(medium.p)));
  h_vsat = Medium.specificEnthalpy(Medium.setDewState(Medium.setSat_p(medium.p)));
  if portMixed then
    m_flow_a_inflow= max(sum(port_a.m_flow),0);
    m_flow_b_inflow= max(sum(port_b.m_flow),0);
  else
    m_flow_a_inflow= sum({max(port_a[i].m_flow,0) for i in 1:nPorts_a});
    m_flow_b_inflow= sum({max(port_b[i].m_flow,0) for i in 1:nPorts_b});
  end if;
  m_flow_liquid = -(1-x_abs)*(m_flow_a_inflow+m_flow_b_inflow)*eta_sep;
  port_Liquid.m_flow = m_flow_liquid;
  port_Liquid.h_outflow = noEvent(if x_abs > 0 then h_lsat else medium.h);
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
<p>Two-phase volume that takes a part of the incoming liquid out through <code>port_Liquid</code>. The liquid in the inflow is found from the steam quality of the volume, not from that of the inflow.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The fluid that leaves through <code>port_a</code> and <code>port_b</code> has the mixed state of the volume, so it carries liquid even with <code>eta_sep=1</code>. <code>MoistureSeparator</code> sends out the dried steam instead.</li>
<li>Only inflow drives <code>port_Liquid</code>: it does not drain liquid that is already in the volume, whatever pressure is connected to it.</li>
</ul>
</html>"));
end Separator;
