within TRANSFORM.Nuclear.ReactorKinetics.Data.Tritium;
record FLiBe "Li-6, Li-7, Be-9 and He-6 of FLiBe salt"
  extends PartialTritium(
    extraPropertiesNames={"Li-6","Li-7","Be-9","He-6"},
    C_nominal=fill(1e14, nC),
    lambdas={0,0,0,log(2)/0.8},
    // Li-6: 148.032 b in all, of which sigmasT makes tritium; sigmasA is the rest
    sigmasA=1e-28*{0.006,0,3.63e-3,0},
    sigmasT=1e-28*{148.026,1e-3,0,0},
    parents=[[0,0,0,1]; [0,0,0,0]; [0,0,0,0]; [0,0,0,0]]);
  annotation (defaultComponentName="data",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Substances that form tritium in lithium beryllium fluoride salt (FLiBe):</p>
<ul>
<li>Li-6 makes tritium with 148.026 barn, Li-7 with 0.001 barn.</li>
<li>Be-9 absorbs neutrons with 0.00363 barn. In a reactor this forms He-6, which decays to Li-6; the models leave the He-6 out (see below).</li>
<li>He-6 decays to Li-6 with a half-life of 0.8 s.</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>The cross-sections are averages over the spectrum of a reactor, and their source is not known. They are not values for 2200 m/s, for which Li-6 has about 940 barn. For another reactor, enter its own.</li>
<li>The tritium from Be-9 by way of He-6 and Li-6 is not calculated: the kinetics models remove the Be-9 that absorbs a neutron, but make no He-6 from it. This matters only over long times, once much of the Li-6 of the fresh salt is used up. That takes about <code>1/(sigmasT*phi)</code>, two years at a flux <code>phi</code> of 1e14 1/(cm2.s). With 99.995 % Li-7 the models then miss a fifth of the tritium, and more than half after ten years: without this path Li-6 goes to zero, while in a reactor about 2.5 atoms per 100000 of Be-9 remain.</li>
<li>The amounts of lithium and beryllium are not part of the record. The kinetics model asks for them.</li>
</ul>
</html>"));
end FLiBe;
