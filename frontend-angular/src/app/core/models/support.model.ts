export type TicketStatus = 'open' | 'in_progress' | 'resolved' | 'closed';
export type TicketPriority = 'low' | 'medium' | 'high' | 'critical';

export interface SupportTicket {
  id: number;
  user_id?: number;
  subject: string;
  description: string;
  status: TicketStatus;
  priority: TicketPriority;
  replies?: TicketReply[];
  user?: { id: number; first_name: string; last_name: string; email: string };
  created_at?: string;
  updated_at?: string;
}

export interface TicketReply {
  id: number;
  ticket_id: number;
  user_id?: number;
  message: string;
  is_staff?: boolean;
  created_at?: string;
}

export interface TicketCreate {
  subject: string;
  description: string;
  priority?: TicketPriority;
}
