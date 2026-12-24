within TRANSFORM.Nuclear.ReactorKinetics.Data.DecayHeat;
record decayHeat_11_TRACEdefault
  "11 groups | TRACE default, shortest-lived first"
  extends PartialDecayHeat_powerBased(
    extraPropertiesNames=TRANSFORM.Utilities.Strings.fillNumString(11,
        "DHGroup"),
    C_nominal=fill(1e14, nC),
    lambdas={1.772,0.5774,0.06743,6.214e-03,4.739e-04,4.810e-05,
        5.344e-06,5.726e-07,1.036e-07,2.959e-08,7.585e-10},
    efs={2.99e-03,8.25e-03,0.01550,0.01935,0.01165,6.45e-03,2.31e-03,
        1.64e-03,8.5e-04,4.3e-04,5.7e-04});
  annotation (defaultComponentName="data",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Eleven decay heat groups, the default of the thermal-hydraulic code TRACE. The decay constants go from 1.772 1/s (half-life 0.4 s) to 7.585e-10 1/s (29 years).</p>
<p>The fractions add up to 0.06999: after long operation the decay heat is 7.0 % of the fission power. Without fission it falls to 5.0 % after 10 s, 1.3 % after one hour and 0.5 % after one day.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>There are no groups for U-239 and Np-239, which add decay heat in fuel with U-238.</li>
<li>The kinetics model starts by default with the groups filled as after long operation at constant power. After short operation the slow groups hold less.</li>
</ul>
</html>"));
end decayHeat_11_TRACEdefault;
