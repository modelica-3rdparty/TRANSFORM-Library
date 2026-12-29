within TRANSFORM.Fluid.Volumes;
model MoistureSeparator "Moisture separator model with dried steam at the outlet"
  extends BaseClasses.PartialSimpleVolume(
    redeclare replaceable package Medium =
        Modelica.Media.Interfaces.PartialTwoPhaseMedium,
    mb=port_a.m_flow + port_b.m_flow + port_Liquid.m_flow,
    Ub=port_a.m_flow*actualStream(port_a.h_outflow) + port_b.m_flow*
        actualStream(port_b.h_outflow) + Q_flow_internal + Q_gen + port_Liquid.m_flow
        *actualStream(port_Liquid.h_outflow),
    mXib=port_a.m_flow*actualStream(port_a.Xi_outflow) + port_b.m_flow*
        actualStream(port_b.Xi_outflow) + port_Liquid.m_flow*actualStream(
        port_Liquid.Xi_outflow),
    mCb=port_a.m_flow*actualStream(port_a.C_outflow) + port_b.m_flow*
        actualStream(port_b.C_outflow) + mC_flow_internal + mC_gen +
        port_Liquid.m_flow*actualStream(port_Liquid.C_outflow));

  // No start pressure: this port sets the flow, its pressure is that of the volume beside it
  Interfaces.FluidPort_Flow port_Liquid(redeclare package Medium = Medium) "Fluid port for the separated liquid" annotation (Placement(transformation(extent={{-50,-50},{
            -30,-30}}), iconTransformation(extent={{-50,-50},{-30,-30}})));

  input SI.Efficiency eta_sep(
    min=0,
    max=1) = 1.0 "Fraction of the liquid in the inflow that is separated" annotation(Dialog(group="Inputs"));

  SI.MassFlowRate m_cond "Mass flow rate at port_Liquid";
  SI.MassFraction x_abs "Steam quality of the volume";
  SI.Pressure p_crit=Medium.fluidConstants[1].criticalPressure "Critical pressure";
  SI.SpecificEnthalpy h_lsat "Saturated liquid specific enthalpy";
  SI.SpecificEnthalpy h_vsat "Saturated vapor specific enthalpy";
  SI.SpecificEnthalpy enthalpy_usedfor_inlet "Specific enthalpy of the flow at port_a";

equation

  x_abs = noEvent(if medium.p/p_crit < 1.0 then max(0.0, min(1.0, (medium.h -
    h_lsat)/max(h_vsat - h_lsat, 1e-6))) else 1.0) "Steam quality";

  h_lsat = Medium.specificEnthalpy(Medium.setBubbleState(Medium.setSat_p(medium.p)));
  h_vsat = Medium.specificEnthalpy(Medium.setDewState(Medium.setSat_p(medium.p)));
  assert(x_abs > 0, "Steam separator is full with liquid.");

  m_cond = -max(0, 1 - x_abs)*(max(port_a.m_flow, 0) + max(port_b.m_flow, 0))*eta_sep;

  port_Liquid.m_flow = m_cond;
  port_Liquid.h_outflow = h_lsat;
  port_Liquid.Xi_outflow = medium.Xi;
  port_Liquid.C_outflow = C;

  port_b.h_outflow = (medium.h-(1-x_abs)*eta_sep*h_lsat)/(1-(1-x_abs)*eta_sep);
  // port_b.h_outflow = h_lsat + eta_sep*(h_vsat - h_lsat); // <- old simple version
  port_b.Xi_outflow = medium.Xi;
  port_b.p = medium.p - medium.d*g_n*0.5*geometry.dheight;
  port_b.C_outflow = C;

  port_a.p = medium.p + medium.d*g_n*0.5*geometry.dheight;
  port_a.h_outflow = medium.h;
  port_a.Xi_outflow = medium.Xi;
  port_a.C_outflow = C;

  enthalpy_usedfor_inlet = actualStream(port_a.h_outflow);

  annotation (defaultComponentName="separator", Documentation(info="<html>
<p>Steam volume that takes the fraction <code>eta_sep</code> of the liquid in the steam flow out through <code>port_Liquid</code>, and sends the steam out of <code>port_b</code> with only the rest of that liquid. In <code>Separator</code> the steam leaves at the mixed state of the volume; <code>port_Liquid</code> works as in <code>Separator_2phaseOnly</code>: only inflow drives it, and the run stops when the volume is all liquid.</p>
<h4>Use</h4>
<ul>
<li>Let the steam enter at <code>port_a</code> and leave at <code>port_b</code>: fluid that flows out of <code>port_a</code> is not dried.</li>
<li>Start from wet or dry steam: set <code>p_start</code>, <code>use_T_start=false</code> and <code>h_start</code>. The default start is cold liquid, which stops the run.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/Volumes/MoistureSeparator.html\">Steam separators</a> (web page).</p>
</html>", revisions="<html>
<p>2020-04 | Daniel Mikkelson</p>
</html>"));
end MoistureSeparator;
