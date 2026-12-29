import { useEffect, useState } from 'react'
import api from '../api'
import './AIAssistant.css'

// Render a small, safe Markdown subset using React text nodes, not raw HTML.
function formatInline(text) {
  return text.split(/(\*\*[^*]+\*\*)/g).map((part, index) =>
    part.startsWith('**') && part.endsWith('**')
      ? <strong key={index}>{part.slice(2, -2)}</strong>
      : part
  )
}

function TutorAnswer({ text }) {
  return text.split(/\r?\n/).map((line, index) => {
    const trimmed = line.trim()
    const heading = trimmed.match(/^#{1,6}\s+(.+)$/)
    const bullet = trimmed.match(/^[-*+]\s+(.+)$/)
    if (!trimmed) return <div key={index} className="answer-gap" aria-hidden="true" />
    if (/^(?:-{3,}|\*{3,})$/.test(trimmed)) return <hr key={index} />
    if (heading) return <h3 key={index}>{formatInline(heading[1])}</h3>
    if (bullet) return <div key={index} className="answer-bullet">• {formatInline(bullet[1])}</div>
    return <div key={index}>{formatInline(line)}</div>
  })
}

function AIAssistant() {
  const [question, setQuestion] = useState('')
  const [answer, setAnswer] = useState('')
  const [subject, setSubject] = useState('')
  const [selectedSubject, setSelectedSubject] = useState('')
  const [availableSubjects, setAvailableSubjects] = useState([])
  const [grounding, setGrounding] = useState(null)
  const [mode, setMode] = useState('')
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState('')

  useEffect(() => {
    const loadSubjects = async () => {
      try {
        const response = await api.get('/student/ai/context-options')
        const subjects = response.data?.subjects || []
        const next = subjects.filter(Boolean)
        setAvailableSubjects(next)
      } catch (err) {
        console.error(err)
      }
    }
    loadSubjects()
  }, [])

  useEffect(() => {
    if (availableSubjects.length > 0 && !selectedSubject) {
      setSelectedSubject('')
    }
  }, [availableSubjects, selectedSubject])

  const askAI = async (e) => {
    e.preventDefault()

    if (!question.trim() || loading) return

    setLoading(true)
    setError('')
    setAnswer('')
    setSubject('')
    setGrounding(null)
    setMode('')

    try {
      const response = await api.post('/student/ai', {
        question: question.trim(),
        subject: selectedSubject || undefined,
      })

      setSubject(response.data.subject || '')
      setMode(response.data.mode === 'local' ? 'local' : 'offline')
      setAnswer(response.data.answer || '')
      setGrounding(response.data.grounding || null)
    } catch (err) {
      console.error(err)

      if (err.response?.data?.error) {
        setError(err.response.data.error)
      } else {
        setError('Unable to connect to the AI Assistant.')
      }
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="ai-page">
      <div className="ai-container">

        {/* Header */}
        <section className="ai-header">
          <div className="ai-avatar">
            🤖
          </div>

          <div>
            <h1>Siksha Sarathi AI</h1>
            <p>Your personal learning assistant</p>
          </div>

          <div className={`online-status ${error ? 'failed' : mode === 'offline' ? 'limited' : ''}`}>
            <span></span>
            {loading ? 'Preparing answer' : error ? 'Request failed' : mode === 'offline' ? 'Limited offline help' : 'Ready to ask'}
          </div>
        </section>

        {/* Introduction */}
        {!answer && !loading && !error && (
          <section className="ai-welcome">
            <div className="welcome-icon">✨</div>

            <h2>How can I help you today?</h2>

            <p>
              Ask about Mathematics, Science, English, Nepali or Social Studies.
              Answers are generated on the local school computer when the model is available. Limited offline help remains available.
            </p>

            <div className="suggestions">
              <button
                onClick={() =>
                  setQuestion('Explain Newton’s first law of motion.')
                }
              >
                🔬 Explain a science concept
              </button>

              <button
                onClick={() =>
                  setQuestion('How do I solve a quadratic equation?')
                }
              >
                📐 Help with mathematics
              </button>

              <button
                onClick={() =>
                  setQuestion('Explain this English grammar topic.')
                }
              >
                📖 Help with English
              </button>
            </div>
          </section>
        )}

        {/* Thinking */}
        {loading && (
          <div className="ai-message">
            <div className="message-avatar">🤖</div>

            <div className="thinking-box">
              <span>Thinking</span>
              <div className="thinking-dots">
                <i></i>
                <i></i>
                <i></i>
              </div>
            </div>
          </div>
        )}

        {/* Answer */}
        {answer && (
          <section className="answer-section">

            <div className="ai-message">

              <div className="message-avatar">
                🤖
              </div>

              <div className="answer-content">

                <div className="answer-top">
                  <strong>Siksha Sarathi AI</strong>

                  {subject && (
                    <span className="subject-badge">
                      {subject}
                    </span>
                  )}

                  <span className={`assistant-mode ${mode}`}>
                    {mode === 'local' ? 'Local AI response' : 'Rule-based offline helper'}
                  </span>
                </div>

                <div className="grounding-indicator">
                  {mode === 'offline' ? 'The local model is unavailable or disabled. This is limited rule-based help.' : (
                    <>
                      {grounding?.status === 'grounded' && 'School context supplied to local model'}
                      {grounding?.status === 'partial_grounding' && 'Limited school context supplied'}
                      {grounding?.status === 'general_only' && 'General tutor response'}
                    </>
                  )}
                </div>

                {mode === 'local' && grounding?.sources?.length > 0 && (
                  <div className="grounding-sources">
                    {grounding.sources.map((source, index) => (
                      <span key={`${source.kind}-${index}`} className="source-chip">
                        {source.kind === 'note' ? 'Teacher note' : source.kind === 'recommendation' ? 'Recommendation' : source.kind === 'support_plan' ? 'Teacher plan' : 'General'} · {source.title || source.focus_area || 'Learning source'}
                      </span>
                    ))}
                  </div>
                )}

                <div className="answer-text">
                  <TutorAnswer text={answer} />
                </div>

              </div>

            </div>

          </section>
        )}

        {/* Error */}
        {error && (
          <div className="ai-error">
            ⚠️ {error}
          </div>
        )}

        {/* Input */}
        <form
          onSubmit={askAI}
          className="ai-input-area"
        >
          <div className="subject-picker-wrap">
            <label htmlFor="ai-subject-select">Subject</label>
            <select
              id="ai-subject-select"
              value={selectedSubject}
              onChange={(e) => setSelectedSubject(e.target.value)}
              disabled={loading || availableSubjects.length === 0}
            >
              <option value="">Auto / General</option>
              {availableSubjects.map((subject) => (
                <option key={subject} value={subject}>{subject}</option>
              ))}
            </select>
          </div>

          <textarea
            value={question}
            onChange={(e) => setQuestion(e.target.value)}
            placeholder="Ask your question..."
            rows="3"
            disabled={loading}
            maxLength={1000}
          />

          <div className="input-footer">

            <span>
              {loading
                ? 'AI is preparing your answer...'
                : `${question.length}/1000 characters`}
            </span>

            <button
              type="submit"
              disabled={loading || !question.trim()}
            >
              {loading ? (
                <>
                  <span className="button-spinner"></span>
                  Thinking...
                </>
              ) : (
                <>
                  Ask AI
                  <span>→</span>
                </>
              )}
            </button>

          </div>
        </form>

      </div>
    </div>
  )
}

export default AIAssistant  
