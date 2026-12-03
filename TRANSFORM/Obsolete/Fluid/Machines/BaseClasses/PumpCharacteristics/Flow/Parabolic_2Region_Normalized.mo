within TRANSFORM.Obsolete.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow;
model Parabolic_2Region_Normalized
  "Parabolic | 2 regions | Normalized"
  extends TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.PartialFlowChar;

  parameter Real cs[3]
    "Coefficients defining the equation: head = cs[1]*V_flow^2+cs[2]*V_flow+cs[3]";

    parameter Boolean manual = false;
    parameter Boolean high = true;

    parameter Real HcDesign = 1.0;
protected
  constant SI.Height unit_head=1;
  constant SI.VolumeFlowRate unit_V_flow=1;

  final parameter Real x0=-0.5*cs[2]/cs[1]
    "x-position at which dhead/dV_flow = 0";
  final parameter Real y0=cs[1]*x0^2 + cs[2]*x0 + cs[3]
    "y-Position at which dhead/dV_flow = 0";

  Real x=head/affinityLaw_head/(HcDesign*diameter_nominal^2*N_nominal^2*Modelica.Constants.pi/60);
  Real y=V_flow/affinityLaw_flow/(V_flow_nominal);

  Real x_low;
  Real x_high;
  Real sqroot;

equation

  sqroot = sqrt(cs[2]^2 - 4*cs[1]*(cs[3] - x));

  x_high = (-cs[2] - sqroot)/2*cs[1];
  x_low = (-cs[2] + sqroot)/2*cs[1];

  if not manual then
  if x > (y0 - 0.01) then
    y = x0;
  else
    if y < x0 then
      y = x_low;
    else
      y = x_high;
    end if;
  end if;
  else
    if high then
      y = x_high;
    else y = x_low;
    end if;
  end if;

  annotation (obsolete="Obsolete model - removed in 1.5.0; use TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.PerformanceCurve",
    Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Obsolete: the roots of the parabola are computed wrongly (<code>/2*cs[1]</code> instead of <code>/(2*cs[1])</code>), the choice between the two branches tests the flow rate it solves for, and its normalized head scale has the wrong units. It is kept so that older models still work and will be removed in 1.5.0. Use <code>TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow.PerformanceCurve</code> with three points taken from the parabola.</p>
</html>"));
end Parabolic_2Region_Normalized;
