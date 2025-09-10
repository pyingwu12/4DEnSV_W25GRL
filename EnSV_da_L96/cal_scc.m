function scc=cal_scc(a,b)


da=a-mean(a);
db=b-mean(b);

scc = sum(da.*db,"all") ./ sum(da.^2,"all") ./ sum(db.^2,"all") ;