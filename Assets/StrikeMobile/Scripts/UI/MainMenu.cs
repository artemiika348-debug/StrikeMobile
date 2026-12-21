using UnityEngine;
using UnityEngine.SceneManagement;

namespace StrikeMobile {
    // Attach to a Canvas menu and wire Play button to StartMatch().
    public class MainMenu : MonoBehaviour {
        public string matchScene="Arena";
        public void StartMatch(){ SceneManager.LoadScene(matchScene); }
        public void Quit(){ Application.Quit(); }
    }
}
