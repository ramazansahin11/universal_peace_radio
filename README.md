# Universal Peace Radio (CSE 358 - KNOCK: Design Your Door)

## 1. Project Description
**Universal Peace Radio** is an interactive, multi-dimensional digital artwork designed to transport listeners across a Rick and Morty-style multiverse. Set against the backdrop of an interdimensional broadcast, it channels the spirit of 1973—echoing Bob Dylan's "Knockin' on Heaven's Door" and the cultural atmosphere of the Vietnam War era. It serves as an exploration of farewells, thresholds, and parallel universes, all woven together by a generative AI pipeline.

## 2. Technical Architecture
The project utilizes a decoupled architecture composed of a Go-based backend and a Flutter frontend:
- **Backend (Go/Gin):** Serves as the orchestration layer for the AI models. It handles API routing, concurrent generation tasks via goroutines, and data persistence using PostgreSQL. It is containerized using Docker and intended for deployment on Azure Kubernetes Service (AKS).
- **Frontend (Flutter):** Provides the cross-platform user interface. It manages state transitions, audio playback, and dynamic UI animations (like text animations and planet entrances) to create a seamless, cinematic experience.

## 3. Installation & Setup
### Prerequisites
- Go 1.25+
- Flutter 3.11+
- Docker & Docker Compose
- Azure CLI (for AKS deployment)

### Running the Go Backend
1. **Clone the repository:**
   ```bash
   git clone https://github.com/ramazansahin11/universal-peace-radio.git
   cd universal-peace-radio/backend
   ```
2. **Environment Variables:**
   Copy `.env.example` to `.env` and fill in the required API keys (OpenAI, ElevenLabs, Suno, etc.) and database credentials.
3. **Local Deployment (Docker):**
   ```bash
   docker-compose up --build
   ```
4. **Production Deployment (AKS):**
   ```bash
   az aks get-credentials --resource-group <YourResourceGroup> --name <YourAKSCluster>
   kubectl apply -f k8s/
   ```

### Running the Flutter Frontend
1. **Navigate to the frontend directory:**
   ```bash
   cd ../universal_peace_radio
   ```
2. **Install dependencies:**
   ```bash
   flutter pub get
   ```
3. **Run the application (e.g., on Chrome):**
   ```bash
   flutter run -d chrome
   ```

## 4. AI Techniques & Orchestration
The project integrates multiple generative AI models to build the multiverse:
- **LLM (Anthropic Claude 3.5 Haiku):** Generates narrative text, planet descriptions, and radio host dialogue.
- **TTS (ElevenLabs):** Provides the voices for the interdimensional radio hosts and narrative storytelling.
- **Music Generation (Suno):** Creates the atmospheric background music and variations of thematic tracks.
- **Image Generation (Google Gemini 3.1 Flash Image):** Generates the visual representations of the parallel universes (e.g., Aethelgard) and portal assets.

**Orchestration:** The Go backend leverages goroutines to concurrently fetch data from these various AI APIs, significantly reducing latency and assembling the multimedia response before delivering it to the Flutter frontend. 

## 5. Dependencies
### Go Packages (Backend)
- `github.com/gin-gonic/gin`: HTTP web framework.
- `gorm.io/gorm` & `gorm.io/driver/postgres`: ORM and database driver.
- `github.com/aws/aws-sdk-go-v2`: For AWS cloud services integration (e.g., AWS S3 bucket storage for assets).
- *(Note: Please ensure your AWS configuration and any other required cloud SDKs are properly initialized in your environment).*

### Flutter Dependencies (Frontend)
- `audioplayers` (^6.6.0): For handling background music and TTS audio.
- `animated_text_kit` (^4.3.0): For cinematic text reveals.
- `http` (^1.6.0): For backend communication.

## 6. Artifacts
*(Add screenshots and example outputs here before submitting.)*
- **Planet Aethelgard:** `![Aethelgard](assets/images/planet/aethelgard.jpg)`
- **Portal Interface:** `![Portal](assets/images/portal_interface.png)`

## 7. Academic Integrity & Authorship
- **Transparency:** The assets in this project were generated using Anthropic Claude, ElevenLabs, Suno, and Google Gemini API.
- **Authorship:** While the raw text, audio, and images were AI-generated, the overarching creative vision, the prompt engineering, the software architecture (including the Go concurrency model and AKS deployment strategy), and the philosophical curation are the original work of the student.
- **Contextualization:** The intentional injection of 1973 historical DNA and the Rick and Morty multiverse aesthetic into the generative pipeline demonstrates deliberate artistic direction rather than passive AI usage.
