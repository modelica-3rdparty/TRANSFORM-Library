within TRANSFORM.Nuclear.ReactorKinetics.Examples;
model DecayHeat_Comparison "Decay heat of the data records from 1 s to 300 years after shutdown"
  extends TRANSFORM.Icons.Example;
  parameter SI.Time T_operation=3*365*86400 "Time of operation at constant power before the shutdown";
  Data.DecayHeat.decayHeat_11_TRACEdefault trace "Default of TRACE";
  Data.DecayHeat.decayHeat_94_ANS uranium "Standard, only U-235";
  Data.DecayHeat.decayHeat_94_ANS mixed(fissions={0.2,0.2,0.5,0.1}, captures=0.6) "Standard, used fuel with plutonium";
  SI.Time t=10^time "Time after the shutdown";
  SItf.NonDim y_trace=sum(trace.efs .* (1 .- exp(-trace.lambdas*T_operation)) .* exp(-trace.lambdas*t))
    "Decay heat over fission power before the shutdown";
  SItf.NonDim y_uranium=sum(uranium.efs .* (1 .- exp(-uranium.lambdas*T_operation)) .* exp(-uranium.lambdas*t))
    "Decay heat over fission power before the shutdown";
  SItf.NonDim y_mixed=sum(mixed.efs .* (1 .- exp(-mixed.lambdas*T_operation)) .* exp(-mixed.lambdas*t))
    "Decay heat over fission power before the shutdown";
  Utilities.ErrorAnalysis.UnitTests unitTests(n=3, x={y_trace,y_uranium,y_mixed})
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
  annotation (experiment(StopTime=10, Interval=0.1, Tolerance=1e-06),
    Documentation(info="<html>
<p>Decay heat after three years at constant power. The time of the run is the logarithm of the time after the shutdown: 0 is 1 s, 5 is about a day, 7.5 a year and 10 about 300 years.</p>
<p>Plot <code>y_trace</code>, <code>y_uranium</code> and <code>y_mixed</code> with a logarithmic axis. The standard was made for up to 1e9 s, about 30 years. After that only the groups with the longest lives are left, and in real fuel heavy nuclides give most of the heat, which none of these records contains.</p>
</html>"));
end DecayHeat_Comparison;
