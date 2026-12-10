import math
C={'M':dict(age=0.3742,smk=0.6012,sbp=0.2777,tc=0.1458,hdl=-0.2698,smk_a=-0.0755,sbp_a=-0.0255,tc_a=-0.0281,hdl_a=0.0426,s0=0.9605),
   'F':dict(age=0.4648,smk=0.7744,sbp=0.3131,tc=0.1002,hdl=-0.2606,smk_a=-0.1088,sbp_a=-0.0277,tc_a=-0.0226,hdl_a=0.0613,s0=0.9776)}
SCALE={'moderate':{'M':(-0.1565,0.8009),'F':(-0.3143,0.7701)}}
def score2(sex,age,smoker,sbp,tc_mgdl,hdl_mgdl,region='moderate'):
    c=C[sex]; ca=(age-60)/5; cs=(sbp-120)/20; ct=tc_mgdl/38.67-6; ch=(hdl_mgdl/38.67-1.3)/0.5; s=1 if smoker else 0
    x=c['age']*ca+c['smk']*s+c['sbp']*cs+c['tc']*ct+c['hdl']*ch+c['smk_a']*s*ca+c['sbp_a']*cs*ca+c['tc_a']*ct*ca+c['hdl_a']*ch*ca
    r=1-c['s0']**math.exp(x); s1,s2=SCALE[region][sex]
    return 100*(1-math.exp(-math.exp(s1+s2*math.log(-math.log(1-r)))))
