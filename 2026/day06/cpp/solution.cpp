#include <bits/stdc++.h>
using namespace std;
int main(){
    string line;
    vector<vector<int>> adj(1);
    auto ensure=[&](int v){ if((int)adj.size()<=v) adj.resize(v+1); };
    while(getline(cin,line)){
        if(line.find('-')==string::npos) continue;
        size_t p=line.find('-');
        int a=atoi(line.substr(0,p).c_str());
        string rest=line.substr(p+1);
        stringstream ss(rest);
        string tok;
        while(getline(ss,tok,',')){
            if(tok.empty()) continue;
            int b=atoi(tok.c_str());
            ensure(max(a,b));
            adj[a].push_back(b);
            adj[b].push_back(a);
        }
    }
    int M=adj.size();
    vector<int> nodes;
    for(int i=0;i<M;i++){
        sort(adj[i].begin(),adj[i].end());
        adj[i].erase(unique(adj[i].begin(),adj[i].end()),adj[i].end());
        if(!adj[i].empty()) nodes.push_back(i);
    }
    int cnt=nodes.size();
    int N=(int)llround(sqrt((double)cnt));
    auto bfs=[&](int s){
        vector<int> d(M,-1);
        queue<int> q;
        q.push(s);
        d[s]=0;
        while(!q.empty()){
            int u=q.front();q.pop();
            for(int v:adj[u]) if(d[v]<0){d[v]=d[u]+1;q.push(v);}
        }
        return d;
    };
    int c0=-1;
    for(int v:nodes) if(adj[v].size()==2){c0=v;break;}
    auto d0=bfs(c0);
    int c1=-1;
    for(int v:nodes) if(adj[v].size()==2 && d0[v]==N-1){c1=v;break;}
    auto d1=bfs(c1);
    vector<long long> X(M),Y(M);
    for(int v:nodes){
        X[v]=(d0[v]-d1[v]+N-1)/2;
        Y[v]=(d0[v]+d1[v]-(N-1))/2;
    }
    int mid=(N-1)/2;
    int center=-1;
    for(int v:nodes) if(X[v]==mid&&Y[v]==mid){center=v;break;}
    long long tx[3]={47,29,56},ty[3]={30,59,35};
    for(int t=0;t<8;t++){
        auto tf=[&](int v){
            long long a=X[v],b=Y[v];
            if(t&1) swap(a,b);
            if(t&2) a=-a;
            if(t&4) b=-b;
            return make_pair(a,b);
        };
        auto p1=tf(1);
        long long dx=tx[0]-p1.first,dy=ty[0]-p1.second;
        bool ok=true;
        for(int i=1;i<3;i++){
            auto p=tf(i+1);
            if(p.first+dx!=tx[i]||p.second+dy!=ty[i]) ok=false;
        }
        if(ok){
            auto p=tf(2026);
            printf("%d\n%lld,%lld\n",center,p.first+dx,p.second+dy);
            return 0;
        }
    }
    printf("%d\n-\n",center);
}
