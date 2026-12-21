using UnityEngine;

namespace StrikeMobile {
    public class PlayerHealth : MonoBehaviour {
        public int maxHealth=100;
        public int CurrentHealth { get; private set; }
        void Awake(){ CurrentHealth=maxHealth; }
        public void TakeDamage(int amount){
            CurrentHealth=Mathf.Max(0,CurrentHealth-amount);
            if(CurrentHealth==0) Debug.Log("Player eliminated — round restart logic can be added here.");
        }
    }
}
