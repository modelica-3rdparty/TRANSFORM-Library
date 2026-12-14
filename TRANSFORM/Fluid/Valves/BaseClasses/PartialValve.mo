within TRANSFORM.Fluid.Valves.BaseClasses;
partial model PartialValve "Base model for valves"
  import TRANSFORM.Fluid.Types.CvTypes;
  extends TRANSFORM.Fluid.Valves.BaseClasses.PartialTwoPortTransport(
    dp_start = dp_nominal,
    m_flow_small = 1e-4*m_flow_nominal,
    m_flow_start = m_flow_nominal);
  parameter Modelica.Fluid.Types.CvTypes CvData=Modelica.Fluid.Types.CvTypes.OpPoint
    "Selection of flow coefficient"
   annotation(Dialog(group = "Flow Coefficient"));
  parameter SI.Area Av(
    fixed=if CvData == Modelica.Fluid.Types.CvTypes.Av then true else false,
    start=m_flow_nominal/(sqrt(rho_nominal*dp_nominal))*valveCharacteristic(
        opening_nominal)) "Av (metric) flow coefficient"
   annotation(Dialog(group = "Flow Coefficient",
                     enable = (CvData==Modelica.Fluid.Types.CvTypes.Av)));
  parameter Real Kv = 0 "Kv (metric) flow coefficient [m3/h]"
  annotation(Dialog(group = "Flow Coefficient",
                    enable = (CvData==Modelica.Fluid.Types.CvTypes.Kv)));
  parameter Real Cv = 0 "Cv (US) flow coefficient [USG/min]"
  annotation(Dialog(group = "Flow Coefficient",
                    enable = (CvData==Modelica.Fluid.Types.CvTypes.Cv)));
  parameter SI.Pressure dp_nominal "Nominal pressure drop"
  annotation(Dialog(group="Nominal operating point"));
  parameter Medium.MassFlowRate m_flow_nominal "Nominal mass flowrate"
  annotation(Dialog(group="Nominal operating point"));
  parameter Medium.Density rho_nominal=Medium.density_pTX(Medium.p_default, Medium.T_default, Medium.X_default)
    "Nominal inlet density"
  annotation(Dialog(group="Nominal operating point",
                    enable = (CvData==Modelica.Fluid.Types.CvTypes.OpPoint)));
  parameter Real opening_nominal(min=0,max=1)=1 "Nominal opening"
  annotation(Dialog(group="Nominal operating point",
                    enable = (CvData==Modelica.Fluid.Types.CvTypes.OpPoint)));
  parameter Boolean filteredOpening=false
    "= true, if opening is filtered with a 2nd order CriticalDamping filter"
    annotation(Dialog(group="Filtered opening"),choices(checkBox=true));
  parameter Modelica.Units.SI.Time riseTime=1
    "Rise time of the filter (time to reach 99.6 % of an opening step)"
    annotation (Dialog(group="Filtered opening", enable=filteredOpening));
  parameter Real leakageOpening(min=0,max=1)=1e-3
    "The opening signal is limited by leakageOpening (to improve the numerics)"
    annotation(Dialog(group="Filtered opening",enable=filteredOpening));
  parameter Boolean checkValve=false "= true to prevent reverse flow"
    annotation(Dialog(tab="Assumptions"));
  replaceable function valveCharacteristic =
      TRANSFORM.Fluid.Valves.BaseClasses.ValveCharacteristics.linear
    constrainedby TRANSFORM.Fluid.Valves.BaseClasses.ValveCharacteristics.baseFun
    "Inherent flow characteristic"
    annotation(choicesAllMatching=true);
  parameter SI.Pressure dp_small=dp_nominal/m_flow_nominal*m_flow_small
    "Regularization of zero flow if |dp| < dp_small"
   annotation(Dialog(tab="Advanced"));
public
  constant SI.Area Kv2Av = 27.7e-6 "Conversion factor";
  constant SI.Area Cv2Av = 24.0e-6 "Conversion factor";
  Modelica.Blocks.Interfaces.RealInput opening(min=0, max=1)
    "Valve position in the range 0..1"
                                   annotation (Placement(transformation(
        origin={0,90},
        extent={{-20,-20},{20,20}},
        rotation=270), iconTransformation(
        extent={{-20,-20},{20,20}},
        rotation=270,
        origin={0,80})));
  Modelica.Blocks.Interfaces.RealOutput opening_filtered if filteredOpening
    "Filtered valve position in the range 0..1"
    annotation (Placement(transformation(extent={{60,40},{80,60}}),
        iconTransformation(extent={{60,50},{80,70}})));
  Modelica.Blocks.Continuous.Filter filter(order=2, f_cut=5/(2*Modelica.Constants.pi
        *riseTime)) if filteredOpening
    annotation (Placement(transformation(extent={{34,44},{48,58}})));
protected
  Modelica.Blocks.Interfaces.RealOutput opening_actual
    annotation (Placement(transformation(extent={{60,10},{80,30}})));
block MinLimiter "Limit the signal above a threshold"
 parameter Real uMin=0 "Lower limit of input signal";
  extends Modelica.Blocks.Interfaces.SISO;
equation
  y = smooth(0, noEvent( if u < uMin then uMin else u));
  annotation (
    Documentation(info="<html>
<p>
The block passes its input signal as output signal
as long as the input is above uMin. If this is not the case,
y=uMin is passed as output.
</p>
</html>"), Icon(coordinateSystem(
    preserveAspectRatio=true,
    extent={{-100,-100},{100,100}}), graphics={
    Line(points={{0,-90},{0,68}}, color={192,192,192}),
    Polygon(
      points={{0,90},{-8,68},{8,68},{0,90}},
      lineColor={192,192,192},
      fillColor={192,192,192},
      fillPattern=FillPattern.Solid),
    Line(points={{-90,0},{68,0}}, color={192,192,192}),
    Polygon(
      points={{90,0},{68,-8},{68,8},{90,0}},
      lineColor={192,192,192},
      fillColor={192,192,192},
      fillPattern=FillPattern.Solid),
    Line(points={{-80,-70},{-50,-70},{50,70},{64,90}}),
    Text(
      extent={{-150,-150},{150,-110}},
      textColor={0,0,0},
            textString="uMin=%uMin"),
    Text(
      extent={{-150,150},{150,110}},
      textString="%name",
      textColor={0,0,255})}),
    Diagram(coordinateSystem(
    preserveAspectRatio=true,
    extent={{-100,-100},{100,100}}), graphics={
    Line(points={{0,-60},{0,50}}, color={192,192,192}),
    Polygon(
      points={{0,60},{-5,50},{5,50},{0,60}},
      lineColor={192,192,192},
      fillColor={192,192,192},
      fillPattern=FillPattern.Solid),
    Line(points={{-60,0},{50,0}}, color={192,192,192}),
    Polygon(
      points={{60,0},{50,-5},{50,5},{60,0}},
      lineColor={192,192,192},
      fillColor={192,192,192},
      fillPattern=FillPattern.Solid),
    Line(points={{-50,-40},{-30,-40},{30,40},{50,40}}),
    Text(
      extent={{46,-6},{68,-18}},
      textColor={128,128,128},
      textString="u"),
    Text(
      extent={{-30,70},{-5,50}},
      textColor={128,128,128},
      textString="y"),
    Text(
      extent={{-58,-54},{-28,-42}},
      textColor={128,128,128},
      textString="uMin"),
    Text(
      extent={{26,40},{66,56}},
      textColor={128,128,128},
      textString="uMax")}));
end MinLimiter;
  MinLimiter minLimiter(uMin=leakageOpening)
    annotation (Placement(transformation(extent={{10,44},{24,58}})));
initial equation
  if CvData == CvTypes.Kv then
    Av = Kv*Kv2Av "Unit conversion";
  elseif CvData == CvTypes.Cv then
    Av = Cv*Cv2Av "Unit conversion";
  end if;
equation
  // Isenthalpic state transformation (no storage and no loss of energy)
  port_a.h_outflow = inStream(port_b.h_outflow);
  port_b.h_outflow = inStream(port_a.h_outflow);
  connect(filter.y, opening_filtered) annotation (Line(
      points={{48.7,51},{60,51},{60,50},{70,50}},
      color={0,0,127}));
  if filteredOpening then
     connect(filter.y, opening_actual);
  else
     connect(opening, opening_actual);
  end if;
  connect(minLimiter.y, filter.u) annotation (Line(
      points={{24.7,51},{32.6,51}},
      color={0,0,127}));
  connect(minLimiter.u, opening) annotation (Line(
      points={{8.6,51},{0,51},{0,90}},
      color={0,0,127}));
  annotation (
    Icon(coordinateSystem(
        preserveAspectRatio=true,
        extent={{-100,-100},{100,100}}), graphics={
        Line(points={{0,52},{0,0}}),
        Rectangle(
          extent={{-20,60},{20,52}},
          lineColor={0,0,0},
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{-100,50},{100,-50},{100,50},{0,0},{-100,-50},{-100,50}},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Polygon(
          points=DynamicSelect({{-100,0},{100,-0},{100,0},{0,0},{-100,-0},{
              -100,0}}, {{-100,50*opening_actual},{-100,50*opening_actual},{100,-50*
              opening},{100,50*opening_actual},{0,0},{-100,-50*opening_actual},{-100,50*
              opening}}),
          fillColor={0,255,0},
          lineColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Polygon(points={{-100,50},{100,-50},{100,50},{0,0},{-100,-50},{-100,
              50}}, lineColor={0,0,0}),
        Ellipse(visible=filteredOpening,
          extent={{-40,94},{40,14}},
          lineColor={0,0,127},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Line(visible=filteredOpening,
          points={{-20,25},{-20,63},{0,41},{20,63},{20,25}},
          thickness=0.5),
        Line(visible=filteredOpening,
          points={{40,60},{60,60}},
          color={0,0,127})}),
    Documentation(info="<html>
<p>Base model of the valves with a flow coefficient, following the standards IEC 534 and ISA S.75 for valve sizing. The equations are regularized around zero pressure drop. The valve is adiabatic, and changes in kinetic energy from inlet to outlet are neglected.</p>
<h4>Equations</h4>
<p><code>CvData</code> selects how the flow coefficient of the fully open valve is given:</p>
<ul>
<li><code>Av</code>: metric coefficient, as an area in m<sup>2</sup></li>
<li><code>Kv</code>: metric coefficient in m<sup>3</sup>/h</li>
<li><code>Cv</code>: US coefficient in USG/min</li>
<li><code>OpPoint</code>: calculated from the operating point <code>dp_nominal</code>, <code>m_flow_nominal</code>, <code>rho_nominal</code> and <code>opening_nominal</code>, and <code>p_nominal</code> in the compressible valves; set <code>rho_nominal</code> to the density at the inlet of the valve there, because it does not follow the other values</li>
</ul>
<p>With <code>Av</code>, <code>Kv</code> or <code>Cv</code>, <code>dp_nominal</code> and <code>m_flow_nominal</code> only set start values and the width of the smoothing around zero flow. The flow curve is smoothed below <code>dp_small</code>; increase it if a valve with a very low pressure drop causes numerical problems. The <a href=\"modelica://Modelica.Fluid.UsersGuide.ComponentDefinition.ValveCharacteristics\">User's Guide</a> of Modelica.Fluid explains <code>Kv</code> and <code>Cv</code> in detail.</p>
<h4>Use</h4>
<ul>
<li>With <code>checkValve = true</code> the flow stops when the outlet pressure is above the inlet pressure; otherwise it reverses. Use the option only when needed, as it makes the model harder to solve.</li>
<li><code>valveCharacteristic</code> sets how the flow coefficient depends on the opening. Quadratic and equal percentage characteristics are provided, and any function can be used. The figures show the flow at constant pressures while the opening changes steadily:</li>
</ul>
<blockquote>
<img src=\"modelica://Modelica/Resources/Images/Fluid/Components/ValveCharacteristics1a.png\"
     alt=\"ValveCharacteristics1a.png\"><br>
<img src=\"modelica://Modelica/Resources/Images/Fluid/Components/ValveCharacteristics1b.png\"
     alt=\"Components/ValveCharacteristics1b.png\">
</blockquote>
<ul>
<li>With <code>filteredOpening = true</code> a second-order filter (critical damping) delays the opening, as the drive of a valve does. The filter reaches 99.6 % of a step after <code>riseTime</code>; its cut-off frequency is <code>5/(2*pi*riseTime)</code>. The valve then follows the output <code>opening_filtered</code>.</li>
<li>The filter's input is kept at or above <code>leakageOpening</code>, so the valve never closes fully. A fully closed valve can change the structure of the flow network and make it singular.</li>
</ul>
<p>The icon without and with the filter:</p>
<blockquote>
<img src=\"modelica://Modelica/Resources/Images/Fluid/Components/FilteredValveIcon.png\"
     alt=\"FilteredValveIcon.png\">
</blockquote>
<p><code>opening</code> and <code>opening_filtered</code> with <code>riseTime</code> = 1 s and <code>leakageOpening</code> = 0.02:</p>
<blockquote>
<img src=\"modelica://Modelica/Resources/Images/Fluid/Components/ValveFilteredOpening.png\"
     alt=\"ValveFilteredOpening.png\">
</blockquote>
</html>",
      revisions="<html>
<ul>
<li><i>Sept. 5, 2010</i>
    by <a href=\"mailto:martin.otter@dlr.de\">Martin Otter</a>:<br>
    Optional filtering of opening introduced, based on a proposal
    from Mike Barth (Universitaet der Bundeswehr Hamburg) +
    Documentation improved.</li>
<li><i>2 Nov 2005</i>
    by <a href=\"mailto:francesco.casella@polimi.it\">Francesco Casella</a>:<br>
       Adapted from the ThermoPower library.</li>
</ul>
</html>"));
end PartialValve;
