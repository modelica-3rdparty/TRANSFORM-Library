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
        coordinateSystem(preserveAspectRatio=false)));
end FLiBe;
