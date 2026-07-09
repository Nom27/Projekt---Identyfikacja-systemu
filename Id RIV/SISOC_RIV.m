function p_LS = SISOC_RIV(we)

global P_LS

yF0 = we(1);
yF1 = we(2);
yF2 = we(3);
xF0=we(4);
xF1=we(5);
uF0 = we(6);
uF1 = we(7);
p_LS1 = we(8:11);

phi = [-yF1; -yF0; uF1; uF0];
z = [-xF1; -xF0; uF1; uF0]; %[-xt1; -xt2; ut1; ut2]

P_LS = P_LS - P_LS*(z*phi')*P_LS/(1+phi'*P_LS*z);
k = P_LS*z;
epsilon = yF2 - phi'*p_LS1;
p_LS = p_LS1 + k*epsilon;

end