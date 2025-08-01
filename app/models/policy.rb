class Policy < ApplicationRecord
  # Enums
  enum :status, { ativa: 'ativa', cancelada: 'cancelada', vencida: 'vencida', suspensa: 'suspensa' }

  # Associations
  belongs_to :cliente, class_name: 'User', foreign_key: 'cliente_id'

  # Validations
  validates :numero, presence: true, uniqueness: true, format: { with: /\A\d{12}\z/, message: "deve ter 12 dígitos" }
  validates :cliente_id, presence: true
  validates :inicio_vigencia, presence: true
  validates :fim_vigencia, presence: true
  validates :status, presence: true
  validates :valor, presence: true, numericality: { greater_than: 0 }
  validates :premio, presence: true, numericality: { greater_than: 0 }
  validates :tipo_cobertura, presence: true
  validate :fim_vigencia_after_inicio_vigencia

  # Callbacks
  before_validation :set_default_status, on: :create

  # Scopes
  scope :ativas, -> { where(status: 'ativa') }
  scope :por_cliente, ->(cliente_id) { where(cliente_id: cliente_id) }
  scope :not_deleted, -> { where(deleted_at: nil) }
  scope :deleted, -> { unscoped.where.not(deleted_at: nil) }
  scope :with_deleted, -> { unscoped }

  # Soft delete methods
  def soft_delete
    update(deleted_at: Time.current, status: 'cancelada')
  end

  def soft_delete!
    update!(deleted_at: Time.current, status: 'cancelada')
  end

  def restore
    # Ao restaurar, mantém o status original ou volta para 'ativa' se estava ativa
    original_status = status == 'cancelada' && deleted_at.present? ? 'ativa' : status
    update(deleted_at: nil, status: original_status)
  end

  def restore!
    # Ao restaurar, mantém o status original ou volta para 'ativa' se estava ativa
    original_status = status == 'cancelada' && deleted_at.present? ? 'ativa' : status
    update!(deleted_at: nil, status: original_status)
  end

  def deleted?
    deleted_at.present?
  end

  # Override default scope to exclude deleted records
  default_scope { where(deleted_at: nil) }

  private

  def set_default_status
    self.status = 'ativa' if status.blank?
  end

  def fim_vigencia_after_inicio_vigencia
    return if inicio_vigencia.blank? || fim_vigencia.blank?
    
    if fim_vigencia <= inicio_vigencia
      errors.add(:fim_vigencia, "must be after inicio_vigencia")
    end
  end
end
