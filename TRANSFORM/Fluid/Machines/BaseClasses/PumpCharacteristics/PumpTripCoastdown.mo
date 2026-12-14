within TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics;
function PumpTripCoastdown "Flow rate after a pump trip from its half time"
  input Real x "Flow rate at the trip";
  input SI.Time t "Time since the trip";
  input SI.Time t_half "Time to reach half of initial flow rate";
  output Real y "Flow rate";
algorithm
  y :=x/(1 + t/t_half);

  annotation (Documentation(info="<html>
<p>Flow rate after a pump trip, <code>y = x/(1 + t/t_half)</code> [Fanning2020]. The time <code>t</code> counts from the trip and must not be negative: before the trip use <code>x</code> itself.</p>
<h4>References</h4>
<p>[Fanning2020] Fanning, T. H. and Sumner, T. <i>Versatile Test Reactor Pump Coastdown Assessment</i>. Transactions of the American Nuclear Society, 123, 987-988, 2020. doi:10.13182/T123-33119</p>
</html>"));
end PumpTripCoastdown;
