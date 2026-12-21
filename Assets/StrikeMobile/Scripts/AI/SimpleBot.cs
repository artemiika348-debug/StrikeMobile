using UnityEngine;
using UnityEngine.AI;

namespace StrikeMobile {
    [RequireComponent(typeof(NavMeshAgent))]
    public class SimpleBot : MonoBehaviour {
        public Transform player;
        public float detectRange=24, attackRange=14, attackCooldown=1f;
        public int damage=8;
        NavMeshAgent agent; float nextAttack;
        void Awake(){agent=GetComponent<NavMeshAgent>();}
        void Update(){
            if(!player)return;
            float d=Vector3.Distance(transform.position,player.position);
            if(d<detectRange){agent.SetDestination(player.position); if(d<attackRange && Time.time>nextAttack){nextAttack=Time.time+attackCooldown;}}
        }
    }
}
